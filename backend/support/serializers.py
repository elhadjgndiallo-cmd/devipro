from rest_framework import serializers

from .models import SupportTicket


class SupportTicketSerializer(serializers.ModelSerializer):
    company_name = serializers.CharField(source="company.company_name", read_only=True)

    class Meta:
        model = SupportTicket
        fields = ["id", "company_name", "subject", "message", "status", "created_at"]
        read_only_fields = ["id", "company_name", "status", "created_at"]

    def validate_subject(self, value):
        text = (value or "").strip()
        if not text:
            raise serializers.ValidationError("Indiquez un objet.")
        return text
