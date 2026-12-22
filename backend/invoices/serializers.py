from rest_framework import serializers

from payments.serializers import PaymentSerializer
from quotes.serializers import QuoteSerializer

from .models import Invoice


class InvoiceSerializer(serializers.ModelSerializer):
    amount_paid = serializers.ReadOnlyField()
    balance_due = serializers.ReadOnlyField()
    client_name = serializers.CharField(source="quote.client.name", read_only=True)
    client_phone = serializers.CharField(source="quote.client.phone", read_only=True)
    client_address = serializers.CharField(source="quote.client.address", read_only=True)
    quote_number = serializers.CharField(source="quote.number", read_only=True)
    quote_detail = QuoteSerializer(source="quote", read_only=True)
    payments = PaymentSerializer(many=True, read_only=True)

    class Meta:
        model = Invoice
        fields = [
            "id", "quote", "quote_number", "client_name", "client_phone",
            "client_address", "number", "total",
            "status", "issued_at", "amount_paid", "balance_due",
            "quote_detail", "payments",
        ]
        read_only_fields = ["id", "number", "issued_at"]
