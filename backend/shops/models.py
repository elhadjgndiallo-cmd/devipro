import uuid
from decimal import Decimal

from django.db import models
from django.db.models import Sum
from django.db.models.functions import Coalesce
from django.utils import timezone


class Shop(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="shops"
    )
    name = models.CharField(max_length=150)
    address = models.CharField(max_length=255, blank=True)
    phone = models.CharField(max_length=30, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["name"]

    def __str__(self):
        return self.name


class Product(models.Model):
    class Unit(models.TextChoices):
        PIECE = "piece", "Piece"
        KG = "kg", "Kilogramme"
        L = "l", "Litre"
        UNITE = "unite", "Unite"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="products"
    )
    name = models.CharField(max_length=150)
    sku = models.CharField("Reference", max_length=60, blank=True)
    buy_price = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    sell_price = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    unit = models.CharField(max_length=10, choices=Unit.choices, default=Unit.PIECE)
    min_stock = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["name"]

    def __str__(self):
        return self.name

    def stock_for(self, shop=None):
        qs = self.moves.all()
        if shop is not None:
            qs = qs.filter(shop=shop)
        incoming = qs.filter(kind=StockMove.Kind.ENTREE).aggregate(
            t=Coalesce(Sum("quantity"), Decimal("0"))
        )["t"]
        outgoing = qs.filter(kind=StockMove.Kind.SORTIE).aggregate(
            t=Coalesce(Sum("quantity"), Decimal("0"))
        )["t"]
        return incoming - outgoing


class StockMove(models.Model):
    class Kind(models.TextChoices):
        ENTREE = "entree", "Entree"
        SORTIE = "sortie", "Sortie"

    class Reason(models.TextChoices):
        ACHAT = "achat", "Achat"
        REAPPRO = "reappro", "Reapprovisionnement"
        VENTE = "vente", "Vente"
        PERTE = "perte", "Perte"
        USAGE = "usage", "Usage interne"
        AJUSTEMENT = "ajustement", "Ajustement"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="stock_moves"
    )
    shop = models.ForeignKey(Shop, on_delete=models.CASCADE, related_name="moves")
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="moves")
    kind = models.CharField(max_length=10, choices=Kind.choices)
    reason = models.CharField(max_length=16, choices=Reason.choices, default=Reason.AJUSTEMENT)
    quantity = models.DecimalField(max_digits=14, decimal_places=2)
    unit_price = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    note = models.CharField(max_length=255, blank=True)
    happened_at = models.DateTimeField(default=timezone.now)
    sale = models.ForeignKey(
        "Sale", null=True, blank=True, on_delete=models.SET_NULL, related_name="stock_moves"
    )

    class Meta:
        ordering = ["-happened_at"]

    def __str__(self):
        return f"{self.kind} {self.quantity} {self.product}"


class Sale(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="sales"
    )
    shop = models.ForeignKey(Shop, on_delete=models.CASCADE, related_name="sales")
    number = models.CharField(max_length=30, editable=False)
    total = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    note = models.CharField(max_length=255, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def save(self, *args, **kwargs):
        if not self.number:
            year = timezone.now().year
            count = Sale.objects.filter(company=self.company, number__contains=str(year)).count() + 1
            self.number = f"VT-{year}-{count:03d}"
        super().save(*args, **kwargs)

    def __str__(self):
        return self.number


class SaleLine(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    sale = models.ForeignKey(Sale, on_delete=models.CASCADE, related_name="lines")
    product = models.ForeignKey(Product, on_delete=models.PROTECT, related_name="sale_lines")
    quantity = models.DecimalField(max_digits=14, decimal_places=2)
    unit_price = models.DecimalField(max_digits=14, decimal_places=2)
    amount = models.DecimalField(max_digits=14, decimal_places=2)

    def save(self, *args, **kwargs):
        self.amount = (self.quantity or Decimal("0")) * (self.unit_price or Decimal("0"))
        super().save(*args, **kwargs)


class CashEntry(models.Model):
    class Kind(models.TextChoices):
        IN = "in", "Encaissement"
        OUT = "out", "Decaissement"

    class Category(models.TextChoices):
        VENTE = "vente", "Vente"
        ACHAT = "achat", "Achat"
        DEPENSE = "depense", "Depense"
        AUTRE = "autre", "Autre"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="cash_entries"
    )
    shop = models.ForeignKey(Shop, on_delete=models.CASCADE, related_name="cash_entries")
    kind = models.CharField(max_length=8, choices=Kind.choices)
    category = models.CharField(max_length=12, choices=Category.choices, default=Category.AUTRE)
    amount = models.DecimalField(max_digits=14, decimal_places=2)
    note = models.CharField(max_length=255, blank=True)
    happened_at = models.DateTimeField(default=timezone.now)
    sale = models.ForeignKey(
        Sale, null=True, blank=True, on_delete=models.SET_NULL, related_name="cash_entries"
    )

    class Meta:
        ordering = ["-happened_at"]
