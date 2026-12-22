import uuid

from django.conf import settings
from django.db import models


class Company(models.Model):
    """Profil entreprise (section 4.2 du cahier des charges)."""

    class Status(models.TextChoices):
        PENDING = "pending", "En attente"
        ACTIVE = "active", "Actif"
        SUSPENDED = "suspended", "Suspendu"

    class Currency(models.TextChoices):
        GNF = "GNF", "Franc guineen"
        USD = "USD", "Dollar americain"
        EUR = "EUR", "Euro"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="company"
    )
    company_name = models.CharField(max_length=150)
    logo = models.ImageField(upload_to="logos/", blank=True, null=True)
    address = models.CharField(max_length=255, blank=True)
    phone = models.CharField(max_length=30, blank=True)
    email = models.EmailField(blank=True)
    rccm_nif = models.CharField("RCCM / NIF", max_length=100, blank=True)
    currency = models.CharField(max_length=3, choices=Currency.choices, default=Currency.GNF)
    status = models.CharField(max_length=12, choices=Status.choices, default=Status.PENDING)
    active_until = models.DateField(null=True, blank=True)
    brand_color = models.CharField(max_length=7, default="#1B2A4A")
    accent_color = models.CharField(max_length=7, default="#C68A1F")
    doc_shape = models.CharField(
        max_length=12,
        default="classic",
        choices=[
            ("classic", "Classique"),
            ("rounded", "Arrondi"),
            ("modern", "Bandeau"),
            ("stripe", "Bande laterale"),
        ],
    )
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.company_name

    @property
    def quotes_count(self):
        return self.quotes.count()

    @property
    def total_revenue(self):
        paid_quotes = self.quotes.filter(status="paye").prefetch_related("items")
        return sum((q.total for q in paid_quotes), 0)
