from rest_framework import serializers

from .models import SupportTicket


class SupportTicketSerializer(serializers.ModelSerializer):
    company_name = serializers.CharField(source="company.company_name", read_only=True)

    class Meta:
        model = SupportTicket
        fields = ["id", "company", "company_name", "subject", "message", "status", "created_at"]
        read_only_fields = ["id", "created_at"]
