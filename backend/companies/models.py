import uuid

from django.conf import settings
from django.core.exceptions import ObjectDoesNotExist
from django.db import models
from django.utils import timezone


def company_of(user):
    if user is None:
        return None
    try:
        return user.company
    except ObjectDoesNotExist:
        return None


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
        XOF = "XOF", "Franc CFA"
        GBP = "GBP", "Livre sterling"
        MAD = "MAD", "Dirham marocain"
        CAD = "CAD", "Dollar canadien"
        CHF = "CHF", "Franc suisse"

    class Language(models.TextChoices):
        FR = "fr", "Francais"
        EN = "en", "English"

    class ProfileKind(models.TextChoices):
        PRESTATAIRE = "prestataire", "Prestataire"
        COMMERCANT = "commercant", "Commercant"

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
    language = models.CharField(max_length=8, choices=Language.choices, default=Language.FR)
    profile_kind = models.CharField(
        max_length=16, choices=ProfileKind.choices, default=ProfileKind.PRESTATAIRE
    )
    selected_shop = models.ForeignKey(
        "shops.Shop",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="+",
    )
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
            ("elegant", "Elegant"),
            ("minimal", "Minimal"),
            ("bold", "Contraste"),
            ("frame", "Cadre"),
            ("split", "Duo"),
            ("stamp", "Cachet"),
        ],
    )
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.company_name

    @classmethod
    def expire_overdue(cls):
        """Desactive en masse les comptes dont la date de fin est passee."""
        cls.objects.filter(
            status=cls.Status.ACTIVE,
            active_until__isnull=False,
            active_until__lt=timezone.localdate(),
            user__is_staff=False,
            user__is_superuser=False,
        ).update(status=cls.Status.SUSPENDED)

    def expire_if_needed(self):
        """Passe le compte en suspendu dès que la date de fin est dépassée."""
        user = getattr(self, "user", None)
        if user is not None and (user.is_staff or user.is_superuser):
            return False
        until = self.active_until
        if not until:
            return False
        if hasattr(until, "date"):
            until = until.date()
        if until < timezone.localdate() and self.status != self.Status.SUSPENDED:
            self.status = self.Status.SUSPENDED
            self.save(update_fields=["status"])
            return True
        return False

    def is_usable(self):
        self.expire_if_needed()
        user = getattr(self, "user", None)
        if user is not None and (user.is_staff or user.is_superuser):
            return True
        return self.status == self.Status.ACTIVE

    @property
    def quotes_count(self):
        return self.quotes.count()

    @property
    def total_revenue(self):
        paid_quotes = self.quotes.filter(status="paye").prefetch_related("items")
        return sum((q.total for q in paid_quotes), 0)
