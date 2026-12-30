from django.contrib.auth import get_user_model
from rest_framework import serializers

from .models import Company

User = get_user_model()


class CompanySerializer(serializers.ModelSerializer):
    quotes_count = serializers.ReadOnlyField()
    total_revenue = serializers.ReadOnlyField()
    owner_email = serializers.EmailField(source="user.email", read_only=True)
    owner_name = serializers.SerializerMethodField()
    logo_url = serializers.SerializerMethodField()

    class Meta:
        model = Company
        fields = [
            "id", "company_name", "logo", "logo_url", "address", "phone", "email",
            "rccm_nif", "currency", "language", "status", "created_at",
            "quotes_count", "total_revenue", "owner_email", "owner_name",
            "brand_color", "accent_color", "doc_shape", "active_until",
            "profile_kind", "selected_shop",
        ]
        read_only_fields = [
            "id", "status", "created_at", "logo_url", "active_until", "profile_kind",
            "selected_shop",
        ]
        extra_kwargs = {
            "logo": {"required": False, "allow_null": True},
            "email": {"required": False, "allow_blank": True},
            "address": {"required": False, "allow_blank": True},
            "phone": {"required": False, "allow_blank": True},
            "rccm_nif": {"required": False, "allow_blank": True},
            "currency": {"required": False},
            "language": {"required": False},
            "doc_shape": {"required": False},
            "brand_color": {"required": False},
            "accent_color": {"required": False},
        }

    def get_owner_name(self, obj):
        full = f"{obj.user.first_name} {obj.user.last_name}".strip()
        return full or obj.user.username

    def get_logo_url(self, obj):
        if not obj.logo:
            return None
        request = self.context.get("request")
        url = obj.logo.url
        if url.startswith("/media/") and not url.startswith("/api/media/"):
            url = f"/api{url}"
        if request is not None:
            return request.build_absolute_uri(url)
        return url


class CompanyAdminSerializer(CompanySerializer):
    """Serializer etendu utilise par l'Espace Admin (peut changer le statut)."""

    is_staff = serializers.BooleanField(required=False)
    owner_phone = serializers.CharField(required=False, allow_blank=True)
    owner_name = serializers.CharField(required=False)

    class Meta(CompanySerializer.Meta):
        fields = CompanySerializer.Meta.fields + ["is_staff", "owner_phone"]
        read_only_fields = ["id", "created_at", "logo_url", "profile_kind", "selected_shop"]

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["is_staff"] = instance.user.is_staff
        data["owner_phone"] = instance.user.phone or ""
        full = f"{instance.user.first_name} {instance.user.last_name}".strip()
        data["owner_name"] = full or instance.user.username
        return data

    def update(self, instance, validated_data):
        is_staff = validated_data.pop("is_staff", None)
        owner_phone = validated_data.pop("owner_phone", None)
        owner_name = validated_data.pop("owner_name", None)
        instance = super().update(instance, validated_data)
        user = instance.user
        changed = False
        if owner_phone is not None:
            user.phone = owner_phone
            changed = True
        if owner_name is not None:
            parts = owner_name.strip().split(None, 1)
            user.first_name = parts[0] if parts else ""
            user.last_name = parts[1] if len(parts) > 1 else ""
            changed = True
        if is_staff is not None:
            request = self.context.get("request")
            actor = getattr(request, "user", None)
            if actor and user.pk == actor.pk and not is_staff:
                raise serializers.ValidationError(
                    {"is_staff": "Vous ne pouvez pas retirer votre propre role admin."}
                )
            if user.is_staff and not is_staff:
                remaining = User.objects.filter(is_staff=True).exclude(pk=user.pk).count()
                if remaining < 1:
                    raise serializers.ValidationError(
                        {"is_staff": "Impossible de retirer le dernier administrateur."}
                    )
            user.is_staff = bool(is_staff)
            changed = True
        if changed:
            user.save()
        return instance
