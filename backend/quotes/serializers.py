import json
from datetime import date, datetime

from django.core.exceptions import ObjectDoesNotExist
from django.db import IntegrityError, OperationalError, ProgrammingError, transaction
from django.utils import timezone
from rest_framework import serializers

from .models import Quote, QuoteItem


def _item_fields(item_data):
    allowed = {"service", "label", "description", "unit", "quantity", "unit_price"}
    return {k: v for k, v in item_data.items() if k in allowed}


def _as_date(value):
    if value is None:
        return timezone.localdate()
    if isinstance(value, datetime):
        return timezone.localtime(value).date() if timezone.is_aware(value) else value.date()
    if isinstance(value, date):
        return value
    return timezone.localdate()


class QuoteItemSerializer(serializers.ModelSerializer):
    amount = serializers.ReadOnlyField()

    class Meta:
        model = QuoteItem
        fields = [
            "id", "service", "label", "description", "unit",
            "quantity", "unit_price", "amount",
        ]
        read_only_fields = ["id"]
        extra_kwargs = {
            "service": {"required": False, "allow_null": True},
            "label": {"required": False, "allow_blank": True},
            "unit": {"required": False, "allow_blank": True},
            "description": {"required": False, "allow_blank": True},
        }


class QuoteSerializer(serializers.ModelSerializer):
    items = QuoteItemSerializer(many=True, required=False)
    subtotal = serializers.ReadOnlyField()
    tax_amount = serializers.ReadOnlyField()
    total = serializers.ReadOnlyField()
    client_name = serializers.CharField(source="client.name", read_only=True)
    client_phone = serializers.CharField(source="client.phone", read_only=True)
    client_address = serializers.CharField(source="client.address", read_only=True)
    client_email = serializers.CharField(source="client.email", read_only=True)
    invoice_id = serializers.SerializerMethodField()
    invoice_number = serializers.SerializerMethodField()

    class Meta:
        model = Quote
        fields = [
            "id", "number", "kind", "client", "client_name", "client_phone",
            "client_address", "client_email", "date", "expiration_date",
            "tax_rate", "discount", "note", "status",
            "offer_title", "offer_sections",
            "items", "subtotal", "tax_amount", "total", "created_at",
            "invoice_id", "invoice_number",
        ]
        read_only_fields = ["id", "number", "created_at", "invoice_id", "invoice_number"]
        extra_kwargs = {
            "kind": {"required": False},
            "offer_title": {"required": False, "allow_blank": True},
            "note": {"required": False, "allow_blank": True},
        }

    def _invoice(self, obj):
        try:
            return obj.invoice
        except ObjectDoesNotExist:
            return None

    def get_invoice_id(self, obj):
        invoice = self._invoice(obj)
        return str(invoice.id) if invoice is not None else None

    def get_invoice_number(self, obj):
        invoice = self._invoice(obj)
        return invoice.number if invoice is not None else None

    def validate_offer_sections(self, value):
        if value in (None, "", []):
            return []
        if isinstance(value, str):
            try:
                value = json.loads(value)
            except json.JSONDecodeError:
                raise serializers.ValidationError("Format de sections invalide.")
        if not isinstance(value, list):
            raise serializers.ValidationError("Les sections doivent être une liste.")
        out = []
        for item in value:
            if not isinstance(item, dict):
                continue
            out.append({
                "heading": str(item.get("heading") or "")[:255],
                "body": str(item.get("body") or ""),
            })
        return out

    def validate_client(self, client):
        user = self.context["request"].user
        if client.company.user_id != user.id:
            raise serializers.ValidationError("Ce client n'appartient pas à votre entreprise.")
        return client

    def create(self, validated_data):
        items_data = validated_data.pop("items", None) or []
        user = self.context["request"].user
        try:
            company = user.company
        except ObjectDoesNotExist:
            raise serializers.ValidationError(
                {"detail": "Aucune entreprise n'est associée à ce compte."}
            )
        validated_data["date"] = _as_date(validated_data.get("date"))
        if validated_data.get("expiration_date") is not None:
            validated_data["expiration_date"] = _as_date(validated_data["expiration_date"])

        last_error = None
        for _ in range(8):
            try:
                with transaction.atomic():
                    quote = Quote.objects.create(company=company, **validated_data)
                    for item_data in items_data:
                        QuoteItem.objects.create(quote=quote, **_item_fields(item_data))
                    quote.refresh_from_db()
                    return quote
            except IntegrityError as exc:
                last_error = exc
                validated_data.pop("number", None)
            except (OperationalError, ProgrammingError) as exc:
                raise serializers.ValidationError(
                    {
                        "detail": (
                            "La base de données n'est pas à jour. "
                            "Sur le serveur, lancez : python manage.py migrate"
                        )
                    }
                ) from exc
        raise serializers.ValidationError(
            {"detail": "Impossible d'attribuer un numéro. Réessayez."}
        ) from last_error

    def update(self, instance, validated_data):
        items_data = validated_data.pop("items", None)
        if "date" in validated_data:
            validated_data["date"] = _as_date(validated_data.get("date"))
        if validated_data.get("expiration_date") is not None:
            validated_data["expiration_date"] = _as_date(validated_data["expiration_date"])
        with transaction.atomic():
            for attr, value in validated_data.items():
                setattr(instance, attr, value)
            instance.save()
            if items_data is not None:
                instance.items.all().delete()
                for item_data in items_data:
                    QuoteItem.objects.create(quote=instance, **_item_fields(item_data))
            instance.refresh_from_db()
            invoice = self._invoice(instance)
            if invoice is not None:
                invoice.total = instance.total
                invoice.save(update_fields=["total"])
        return instance
