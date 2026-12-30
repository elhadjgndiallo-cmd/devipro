import re

from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    company_status = serializers.SerializerMethodField()
    active_until = serializers.SerializerMethodField()
    language = serializers.SerializerMethodField()
    currency = serializers.SerializerMethodField()
    profile_kind = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = [
            "id", "email", "username", "phone", "is_staff", "date_joined",
            "company_status", "active_until", "language", "currency", "profile_kind",
        ]
        read_only_fields = [
            "id", "is_staff", "date_joined", "company_status", "active_until",
            "language", "currency", "profile_kind",
        ]

    def _company(self, obj):
        from companies.models import company_of

        return company_of(obj)

    def get_company_status(self, obj):
        company = self._company(obj)
        if company is None:
            return None
        company.expire_if_needed()
        return company.status

    def get_active_until(self, obj):
        company = self._company(obj)
        if company is None or not company.active_until:
            return None
        return company.active_until.isoformat()

    def get_language(self, obj):
        company = self._company(obj)
        return company.language if company is not None else "fr"

    def get_currency(self, obj):
        company = self._company(obj)
        return company.currency if company is not None else "GNF"

    def get_profile_kind(self, obj):
        company = self._company(obj)
        return company.profile_kind if company is not None else "prestataire"


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, validators=[validate_password])
    company_name = serializers.CharField(write_only=True)
    profile_kind = serializers.ChoiceField(
        choices=["prestataire", "commercant"], write_only=True, default="prestataire"
    )
    # L'app envoie le nom complet (ex: "Mamadou Diallo") : ce n'est pas
    # un username Django (espaces interdits). On le traite comme un nom affiché.
    username = serializers.CharField(max_length=150)

    class Meta:
        model = User
        fields = ["id", "email", "username", "phone", "password", "company_name", "profile_kind"]
        extra_kwargs = {
            "username": {"validators": []},
        }

    def _unique_username(self, email):
        base = re.sub(r"[^\w.@+-]", "_", email.split("@")[0])[:40] or "user"
        candidate = base
        n = 1
        while User.objects.filter(username=candidate).exists():
            n += 1
            candidate = f"{base}{n}"
        return candidate

    def create(self, validated_data):
        full_name = validated_data.pop("username").strip()
        company_name = validated_data.pop("company_name")
        profile_kind = validated_data.pop("profile_kind", "prestataire")
        password = validated_data.pop("password")
        parts = full_name.split(None, 1)

        user = User(
            email=validated_data["email"],
            username=self._unique_username(validated_data["email"]),
            phone=validated_data.get("phone", ""),
            first_name=parts[0] if parts else "",
            last_name=parts[1] if len(parts) > 1 else "",
        )
        user.set_password(password)
        user.save()

        from companies.models import Company

        Company.objects.create(
            user=user,
            company_name=company_name,
            status=Company.Status.PENDING,
            profile_kind=profile_kind,
        )
        return user


class DeviProTokenObtainPairSerializer(TokenObtainPairSerializer):
    """Ajoute le statut entreprise au token. L'acces aux services est filtre ailleurs."""

    def validate(self, attrs):
        data = super().validate(attrs)
        data["is_staff"] = bool(self.user.is_staff or self.user.is_superuser)
        from companies.models import company_of

        company = company_of(self.user)
        if company is not None:
            company.expire_if_needed()
            data["company_status"] = company.status
            data["active_until"] = (
                company.active_until.isoformat() if company.active_until else None
            )
            data["language"] = company.language
            data["currency"] = company.currency
            data["profile_kind"] = company.profile_kind
        else:
            data["company_status"] = None
            data["active_until"] = None
            data["language"] = "fr"
            data["currency"] = "GNF"
            data["profile_kind"] = "prestataire"
        return data
