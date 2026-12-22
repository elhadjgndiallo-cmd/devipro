from datetime import date, datetime

from django.utils import timezone
from rest_framework import serializers

from .models import Payment


def _as_date(value):
    if value is None:
        return timezone.localdate()
    if isinstance(value, datetime):
        return timezone.localtime(value).date() if timezone.is_aware(value) else value.date()
    if isinstance(value, date):
        return value
    return timezone.localdate()


class PaymentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Payment
        fields = ["id", "invoice", "amount", "date", "method"]
        read_only_fields = ["id"]

    def validate_invoice(self, invoice):
        request = self.context.get("request")
        if request and invoice.quote.company.user_id != request.user.id:
            raise serializers.ValidationError("Cette facture ne vous appartient pas.")
        return invoice

    def validate_amount(self, amount):
        if amount <= 0:
            raise serializers.ValidationError("Le montant doit être positif.")
        return amount

    def validate(self, attrs):
        invoice = attrs.get("invoice") or getattr(self.instance, "invoice", None)
        amount = attrs.get("amount")
        if invoice is not None and amount is not None:
            due = invoice.balance_due
            if amount > due:
                raise serializers.ValidationError(
                    {"amount": f"Le montant dépasse le solde restant ({due} GNF)."}
                )
        return attrs

    def create(self, validated_data):
        validated_data["date"] = _as_date(validated_data.get("date"))
        payment = super().create(validated_data)
        payment.invoice.refresh_status()
        return payment
