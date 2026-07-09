from rest_framework import serializers

from .models import Company


class CompanySerializer(serializers.ModelSerializer):
    quotes_count = serializers.ReadOnlyField()
    total_revenue = serializers.ReadOnlyField()
    owner_email = serializers.EmailField(source="user.email", read_only=True)
    owner_name = serializers.CharField(source="user.username", read_only=True)

    class Meta:
        model = Company
        fields = [
            "id", "company_name", "logo", "address", "phone", "email",
            "rccm_nif", "currency", "status", "created_at",
            "quotes_count", "total_revenue", "owner_email", "owner_name",
        ]
        read_only_fields = ["id", "status", "created_at"]


class CompanyAdminSerializer(CompanySerializer):
    """Serializer etendu utilise par l'Espace Admin (peut changer le statut)."""

    class Meta(CompanySerializer.Meta):
        read_only_fields = ["id", "created_at"]
