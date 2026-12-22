import re

from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from django.utils import timezone
from rest_framework import serializers
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ["id", "email", "username", "phone", "is_staff", "date_joined"]
        read_only_fields = ["id", "is_staff", "date_joined"]


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, validators=[validate_password])
    company_name = serializers.CharField(write_only=True)
    # L'app envoie le nom complet (ex: "Mamadou Diallo") : ce n'est pas
    # un username Django (espaces interdits). On le traite comme un nom affiché.
    username = serializers.CharField(max_length=150)

    class Meta:
        model = User
        fields = ["id", "email", "username", "phone", "password", "company_name"]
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

        Company.objects.create(user=user, company_name=company_name)
        return user


class DeviProTokenObtainPairSerializer(TokenObtainPairSerializer):
    """Refuse la connexion si le compte entreprise est suspendu ou expire."""

    def validate(self, attrs):
        data = super().validate(attrs)
        if self.user.is_staff or self.user.is_superuser:
            return data
        company = getattr(self.user, "company", None)
        if company is None:
            return data
        today = timezone.localdate()
        if company.active_until and company.active_until < today:
            if company.status != company.Status.SUSPENDED:
                company.status = company.Status.SUSPENDED
                company.save(update_fields=["status"])
        if company.status == company.Status.SUSPENDED:
            raise AuthenticationFailed(
                "Ce compte est suspendu. Contactez un administrateur."
            )
        return data
