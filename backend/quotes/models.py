import uuid
from decimal import Decimal

from django.db import models
from django.utils import timezone


class Quote(models.Model):
    """Devis ou offre commerciale - peut etre converti en facture."""

    class Status(models.TextChoices):
        DRAFT = "brouillon", "Brouillon"
        SENT = "envoye", "Envoye"
        ACCEPTED = "accepte", "Accepte"
        REFUSED = "refuse", "Refuse"
        PAID = "paye", "Paye"

    class Kind(models.TextChoices):
        DEVIS = "devis", "Devis"
        OFFRE = "offre", "Offre"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="quotes"
    )
    client = models.ForeignKey(
        "clients.Client", on_delete=models.CASCADE, related_name="quotes"
    )
    kind = models.CharField(max_length=8, choices=Kind.choices, default=Kind.DEVIS)
    number = models.CharField(max_length=30, editable=False)
    date = models.DateField(default=timezone.localdate)
    expiration_date = models.DateField(null=True, blank=True)
    tax_rate = models.DecimalField(max_digits=5, decimal_places=2, default=Decimal("18.00"))
    discount = models.DecimalField(max_digits=14, decimal_places=2, default=Decimal("0.00"))
    note = models.TextField(blank=True)
    offer_title = models.CharField(max_length=255, blank=True)
    offer_sections = models.JSONField(default=list, blank=True)
    status = models.CharField(max_length=12, choices=Status.choices, default=Status.DRAFT)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]
        constraints = [
            models.UniqueConstraint(
                fields=["company", "number"],
                name="uniq_quote_number_per_company",
            ),
        ]

    def __str__(self):
        return self.number

    def save(self, *args, **kwargs):
        if not self.number:
            self.number = self._generate_number()
        super().save(*args, **kwargs)

    def _generate_number(self):
        year = timezone.now().year
        prefix = f"OF-{year}-" if self.kind == self.Kind.OFFRE else f"DV-{year}-"
        last = (
            Quote.objects.filter(company=self.company, number__startswith=prefix)
            .order_by("-number")
            .values_list("number", flat=True)
            .first()
        )
        n = 1
        if last:
            try:
                n = int(str(last).rsplit("-", 1)[-1]) + 1
            except ValueError:
                n = Quote.objects.filter(company=self.company, number__startswith=prefix).count() + 1
        return f"{prefix}{n:03d}"

    @property
    def subtotal(self):
        return sum((item.amount for item in self.items.all()), Decimal("0.00"))

    @property
    def tax_amount(self):
        return (self.subtotal * self.tax_rate / Decimal("100")).quantize(Decimal("0.01"))

    @property
    def total(self):
        return self.subtotal + self.tax_amount - self.discount


class QuoteItem(models.Model):
    """Ligne d'un devis, ou formule de partenariat d'une offre."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    quote = models.ForeignKey(Quote, on_delete=models.CASCADE, related_name="items")
    service = models.ForeignKey(
        "catalog.Service", on_delete=models.SET_NULL, null=True, blank=True
    )
    label = models.CharField(max_length=150, blank=True)
    description = models.TextField(blank=True)
    unit = models.CharField(max_length=40, blank=True)
    quantity = models.DecimalField(max_digits=10, decimal_places=2, default=Decimal("1.00"))
    unit_price = models.DecimalField(max_digits=14, decimal_places=2)

    @property
    def amount(self):
        return self.quantity * self.unit_price

    def __str__(self):
        return f"{self.description} ({self.quote.number})"
