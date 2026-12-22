import uuid
from decimal import Decimal

from django.db import models
from django.utils import timezone


class Invoice(models.Model):
    """Facture generee a partir d'un devis accepte (section 4.8 / 4.9)."""

    class Status(models.TextChoices):
        UNPAID = "non_paye", "Non paye"
        PARTIAL = "partiel", "Partiellement paye"
        PAID = "paye", "Paye"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    quote = models.OneToOneField(
        "quotes.Quote", on_delete=models.CASCADE, related_name="invoice"
    )
    number = models.CharField(max_length=30, unique=True, editable=False)
    total = models.DecimalField(max_digits=14, decimal_places=2)
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.UNPAID)
    issued_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.number

    def save(self, *args, **kwargs):
        if not self.number:
            year = timezone.now().year
            count = Invoice.objects.filter(number__contains=str(year)).count() + 1
            self.number = f"FA-{year}-{count:03d}"
        super().save(*args, **kwargs)

    @property
    def amount_paid(self):
        return sum((p.amount for p in self.payments.all()), Decimal("0.00"))

    @property
    def balance_due(self):
        return self.total - self.amount_paid

    def refresh_status(self):
        paid = self.amount_paid
        if paid <= 0:
            self.status = self.Status.UNPAID
        elif paid < self.total:
            self.status = self.Status.PARTIAL
        else:
            self.status = self.Status.PAID
            quote = self.quote
            if quote.status != quote.Status.PAID:
                quote.status = quote.Status.PAID
                quote.save(update_fields=["status"])
        self.save(update_fields=["status"])
