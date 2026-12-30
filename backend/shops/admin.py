from django.contrib import admin

from .models import CashEntry, Product, Sale, Shop, StockMove


@admin.register(Shop)
class ShopAdmin(admin.ModelAdmin):
    list_display = ("name", "company", "phone", "created_at")
    search_fields = ("name", "company__company_name")


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = ("name", "sku", "company", "buy_price", "sell_price")
    search_fields = ("name", "sku")


@admin.register(StockMove)
class StockMoveAdmin(admin.ModelAdmin):
    list_display = ("kind", "product", "shop", "quantity", "happened_at")


@admin.register(Sale)
class SaleAdmin(admin.ModelAdmin):
    list_display = ("number", "shop", "total", "created_at")


@admin.register(CashEntry)
class CashEntryAdmin(admin.ModelAdmin):
    list_display = ("kind", "category", "amount", "shop", "happened_at")
