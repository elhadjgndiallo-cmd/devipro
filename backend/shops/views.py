from datetime import datetime
from decimal import Decimal

from django.db import transaction
from django.db.models import Sum
from django.db.models.functions import Coalesce
from django.utils import timezone
from django.utils.dateparse import parse_date
from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import PermissionDenied, ValidationError
from rest_framework.response import Response
from rest_framework.views import APIView

from companies.permissions import IsCompanyActive, IsMerchant

from .models import CashEntry, Product, Sale, Shop, StockMove
from .serializers import (
    CashEntrySerializer,
    ProductSerializer,
    SaleSerializer,
    ShopSerializer,
    StockMoveSerializer,
)


def _company(request):
    return request.user.company


def _shop_from_request(request, company):
    shop_id = request.query_params.get("shop") or request.data.get("shop")
    if shop_id:
        return company.shops.filter(pk=shop_id).first()
    if company.selected_shop_id:
        shop = company.shops.filter(pk=company.selected_shop_id).first()
        if shop:
            return shop
    return company.shops.order_by("created_at").first()


class MerchantMixin:
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsMerchant]


class ShopViewSet(MerchantMixin, viewsets.ModelViewSet):
    serializer_class = ShopSerializer

    def get_queryset(self):
        return Shop.objects.filter(company=_company(self.request))

    def perform_create(self, serializer):
        company = _company(self.request)
        shop = serializer.save(company=company)
        if company.selected_shop_id is None:
            company.selected_shop = shop
            company.save(update_fields=["selected_shop"])

    @action(detail=True, methods=["post"])
    def select(self, request, pk=None):
        shop = self.get_object()
        company = _company(request)
        company.selected_shop = shop
        company.save(update_fields=["selected_shop"])
        return Response(self.get_serializer(shop).data)


class ProductViewSet(MerchantMixin, viewsets.ModelViewSet):
    serializer_class = ProductSerializer

    def get_queryset(self):
        return Product.objects.filter(company=_company(self.request))

    def get_serializer_context(self):
        ctx = super().get_serializer_context()
        company = _company(self.request)
        ctx["shop"] = _shop_from_request(self.request, company)
        return ctx

    def perform_create(self, serializer):
        serializer.save(company=_company(self.request))


class StockMoveViewSet(MerchantMixin, viewsets.ModelViewSet):
    serializer_class = StockMoveSerializer
    http_method_names = ["get", "post", "head", "options"]

    def get_queryset(self):
        qs = StockMove.objects.filter(company=_company(self.request)).select_related("product", "shop")
        shop = self.request.query_params.get("shop")
        product = self.request.query_params.get("product")
        if shop:
            qs = qs.filter(shop_id=shop)
        if product:
            qs = qs.filter(product_id=product)
        return qs

    def perform_create(self, serializer):
        company = _company(self.request)
        shop = serializer.validated_data["shop"]
        product = serializer.validated_data["product"]
        if shop.company_id != company.id or product.company_id != company.id:
            raise PermissionDenied()
        kind = serializer.validated_data["kind"]
        qty = serializer.validated_data["quantity"]
        if kind == StockMove.Kind.SORTIE:
            available = product.stock_for(shop)
            if qty > available:
                raise ValidationError({"quantity": f"Stock insuffisant ({available} disponible)."})
        move = serializer.save(company=company)
        if kind == StockMove.Kind.ENTREE and move.reason == StockMove.Reason.ACHAT:
            CashEntry.objects.create(
                company=company,
                shop=shop,
                kind=CashEntry.Kind.OUT,
                category=CashEntry.Category.ACHAT,
                amount=move.quantity * move.unit_price,
                note=move.note or f"Achat {product.name}",
                happened_at=move.happened_at,
            )


class SaleViewSet(MerchantMixin, viewsets.ModelViewSet):
    serializer_class = SaleSerializer
    http_method_names = ["get", "post", "head", "options"]

    def get_queryset(self):
        qs = Sale.objects.filter(company=_company(self.request)).prefetch_related("lines__product")
        shop = self.request.query_params.get("shop")
        if shop:
            qs = qs.filter(shop_id=shop)
        return qs

    @transaction.atomic
    def perform_create(self, serializer):
        company = _company(self.request)
        shop = serializer.validated_data["shop"]
        if shop.company_id != company.id:
            raise PermissionDenied()
        sale = serializer.save(company=company)
        for line in sale.lines.select_related("product"):
            if line.product.company_id != company.id:
                raise PermissionDenied()
            available = line.product.stock_for(shop)
            if line.quantity > available:
                raise ValidationError(
                    {"lines": f"Stock insuffisant pour {line.product.name} ({available} disponible)."}
                )
            StockMove.objects.create(
                company=company,
                shop=shop,
                product=line.product,
                kind=StockMove.Kind.SORTIE,
                reason=StockMove.Reason.VENTE,
                quantity=line.quantity,
                unit_price=line.product.buy_price,
                note=f"Vente {sale.number}",
                sale=sale,
                happened_at=sale.created_at,
            )
        CashEntry.objects.create(
            company=company,
            shop=shop,
            kind=CashEntry.Kind.IN,
            category=CashEntry.Category.VENTE,
            amount=sale.total,
            note=f"Vente {sale.number}",
            sale=sale,
            happened_at=sale.created_at,
        )


class CashEntryViewSet(MerchantMixin, viewsets.ModelViewSet):
    serializer_class = CashEntrySerializer
    http_method_names = ["get", "post", "head", "options"]

    def get_queryset(self):
        qs = CashEntry.objects.filter(company=_company(self.request)).select_related("shop")
        shop = self.request.query_params.get("shop")
        if shop:
            qs = qs.filter(shop_id=shop)
        return qs

    def perform_create(self, serializer):
        company = _company(self.request)
        shop = serializer.validated_data["shop"]
        if shop.company_id != company.id:
            raise PermissionDenied()
        serializer.save(company=company)


class ReportView(MerchantMixin, APIView):
    def get(self, request):
        company = _company(request)
        shop = _shop_from_request(request, company)
        start, end = _parse_period(request)
        sales = Sale.objects.filter(company=company, created_at__gte=start, created_at__lt=end)
        moves = StockMove.objects.filter(company=company, happened_at__gte=start, happened_at__lt=end)
        cash = CashEntry.objects.filter(company=company, happened_at__gte=start, happened_at__lt=end)
        if shop:
            sales = sales.filter(shop=shop)
            moves = moves.filter(shop=shop)
            cash = cash.filter(shop=shop)

        revenue = sales.aggregate(t=Coalesce(Sum("total"), Decimal("0")))["t"]
        cogs_total = Decimal("0")
        for m in moves.filter(kind=StockMove.Kind.SORTIE, reason=StockMove.Reason.VENTE):
            cogs_total += m.quantity * m.unit_price
        purchases = Decimal("0")
        for m in moves.filter(kind=StockMove.Kind.ENTREE):
            purchases += m.quantity * m.unit_price
        cash_in = cash.filter(kind=CashEntry.Kind.IN).aggregate(t=Coalesce(Sum("amount"), Decimal("0")))["t"]
        cash_out = cash.filter(kind=CashEntry.Kind.OUT).aggregate(t=Coalesce(Sum("amount"), Decimal("0")))["t"]
        expenses = cash.filter(kind=CashEntry.Kind.OUT, category=CashEntry.Category.DEPENSE).aggregate(
            t=Coalesce(Sum("amount"), Decimal("0"))
        )["t"]

        products = Product.objects.filter(company=company)
        stock_value = Decimal("0")
        low = []
        for p in products:
            qty = p.stock_for(shop)
            stock_value += qty * (p.buy_price or Decimal("0"))
            if p.min_stock and qty <= p.min_stock:
                low.append({
                    "id": str(p.id),
                    "name": p.name,
                    "stock": str(qty),
                    "min_stock": str(p.min_stock),
                })

        recent_sales = SaleSerializer(sales.order_by("-created_at")[:8], many=True).data
        return Response({
            "from": start.date().isoformat(),
            "to": end.date().isoformat(),
            "shop": str(shop.id) if shop else None,
            "shop_name": shop.name if shop else None,
            "revenue": str(revenue),
            "cogs": str(cogs_total),
            "margin": str(revenue - cogs_total),
            "purchases": str(purchases),
            "expenses": str(expenses),
            "cash_in": str(cash_in),
            "cash_out": str(cash_out),
            "cash_balance": str(cash_in - cash_out),
            "stock_value": str(stock_value),
            "low_stock": low,
            "sales_count": sales.count(),
            "recent_sales": recent_sales,
        })


def _parse_period(request):
    raw_from = request.query_params.get("from")
    raw_to = request.query_params.get("to")
    today = timezone.localdate()
    start_d = parse_date(raw_from) if raw_from else today.replace(day=1)
    end_d = parse_date(raw_to) if raw_to else today
    if start_d is None:
        start_d = today.replace(day=1)
    if end_d is None:
        end_d = today
    tz = timezone.get_current_timezone()
    start = timezone.make_aware(datetime.combine(start_d, datetime.min.time()), tz)
    end = timezone.make_aware(datetime.combine(end_d, datetime.max.time()), tz)
    return start, end
