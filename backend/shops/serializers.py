from decimal import Decimal

from rest_framework import serializers

from .models import CashEntry, Product, Sale, SaleLine, Shop, StockMove


class ShopSerializer(serializers.ModelSerializer):
    class Meta:
        model = Shop
        fields = ["id", "name", "address", "phone", "created_at"]
        read_only_fields = ["id", "created_at"]


class ProductSerializer(serializers.ModelSerializer):
    stock = serializers.SerializerMethodField()

    class Meta:
        model = Product
        fields = [
            "id", "name", "sku", "buy_price", "sell_price", "unit", "min_stock",
            "stock", "created_at",
        ]
        read_only_fields = ["id", "stock", "created_at"]

    def get_stock(self, obj):
        shop = self.context.get("shop")
        return obj.stock_for(shop)


class StockMoveSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)
    shop_name = serializers.CharField(source="shop.name", read_only=True)

    class Meta:
        model = StockMove
        fields = [
            "id", "shop", "product", "product_name", "shop_name", "kind", "reason",
            "quantity", "unit_price", "note", "happened_at", "sale",
        ]
        read_only_fields = ["id", "product_name", "shop_name", "sale"]

    def validate_quantity(self, value):
        if value <= 0:
            raise serializers.ValidationError("La quantité doit être positive.")
        return value


class SaleLineSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)

    class Meta:
        model = SaleLine
        fields = ["id", "product", "product_name", "quantity", "unit_price", "amount"]
        read_only_fields = ["id", "product_name", "amount"]

    def validate_quantity(self, value):
        if value <= 0:
            raise serializers.ValidationError("La quantité doit être positive.")
        return value


class SaleSerializer(serializers.ModelSerializer):
    lines = SaleLineSerializer(many=True)
    shop_name = serializers.CharField(source="shop.name", read_only=True)

    class Meta:
        model = Sale
        fields = ["id", "shop", "shop_name", "number", "total", "note", "created_at", "lines"]
        read_only_fields = ["id", "number", "total", "created_at", "shop_name"]

    def create(self, validated_data):
        lines_data = validated_data.pop("lines")
        if not lines_data:
            raise serializers.ValidationError({"lines": "Ajoutez au moins un produit."})
        sale = Sale.objects.create(**validated_data)
        total = Decimal("0")
        for line in lines_data:
            qty = line["quantity"]
            price = line["unit_price"]
            amount = qty * price
            total += amount
            SaleLine.objects.create(sale=sale, amount=amount, **line)
        sale.total = total
        sale.save(update_fields=["total"])
        return sale


class CashEntrySerializer(serializers.ModelSerializer):
    shop_name = serializers.CharField(source="shop.name", read_only=True)

    class Meta:
        model = CashEntry
        fields = [
            "id", "shop", "shop_name", "kind", "category", "amount", "note",
            "happened_at", "sale",
        ]
        read_only_fields = ["id", "shop_name", "sale"]
