from rest_framework import serializers

from .models import Invoice


class InvoiceSerializer(serializers.ModelSerializer):
    amount_paid = serializers.ReadOnlyField()
    balance_due = serializers.ReadOnlyField()

    class Meta:
        model = Invoice
        fields = ["id", "quote", "number", "total", "status", "issued_at", "amount_paid", "balance_due"]
        read_only_fields = ["id", "number", "issued_at"]
