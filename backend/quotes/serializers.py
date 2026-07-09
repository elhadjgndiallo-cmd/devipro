from rest_framework import serializers

from .models import Quote, QuoteItem


class QuoteItemSerializer(serializers.ModelSerializer):
    amount = serializers.ReadOnlyField()

    class Meta:
        model = QuoteItem
        fields = ["id", "service", "description", "quantity", "unit_price", "amount"]
        read_only_fields = ["id"]


class QuoteSerializer(serializers.ModelSerializer):
    items = QuoteItemSerializer(many=True)
    subtotal = serializers.ReadOnlyField()
    tax_amount = serializers.ReadOnlyField()
    total = serializers.ReadOnlyField()
    client_name = serializers.CharField(source="client.name", read_only=True)

    class Meta:
        model = Quote
        fields = [
            "id", "number", "client", "client_name", "date", "expiration_date",
            "tax_rate", "discount", "note", "status",
            "items", "subtotal", "tax_amount", "total", "created_at",
        ]
        read_only_fields = ["id", "number", "created_at"]

    def create(self, validated_data):
        items_data = validated_data.pop("items")
        company = self.context["request"].user.company
        quote = Quote.objects.create(company=company, **validated_data)
        for item_data in items_data:
            QuoteItem.objects.create(quote=quote, **item_data)
        return quote

    def update(self, instance, validated_data):
        items_data = validated_data.pop("items", None)
        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()

        if items_data is not None:
            instance.items.all().delete()
            for item_data in items_data:
                QuoteItem.objects.create(quote=instance, **item_data)
        return instance
