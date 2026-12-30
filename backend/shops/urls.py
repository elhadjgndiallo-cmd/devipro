from django.urls import path
from rest_framework.routers import DefaultRouter

from .views import CashEntryViewSet, ProductViewSet, ReportView, SaleViewSet, ShopViewSet, StockMoveViewSet

resources = DefaultRouter()
resources.include_format_suffixes = False
resources.register("products", ProductViewSet, basename="product")
resources.register("stock-moves", StockMoveViewSet, basename="stock-move")
resources.register("sales", SaleViewSet, basename="sale")
resources.register("cash-entries", CashEntryViewSet, basename="cash-entry")

shops = DefaultRouter()
shops.include_format_suffixes = False
shops.register("", ShopViewSet, basename="shop")

urlpatterns = [
    path("reports/", ReportView.as_view(), name="shop-reports"),
] + resources.urls + shops.urls
