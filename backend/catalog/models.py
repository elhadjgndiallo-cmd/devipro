import uuid

from django.db import models


class Service(models.Model):
    """Service ou produit reutilisable dans un devis (section 4.4)."""

    class Unit(models.TextChoices):
        HEURE = "heure", "A l'heure"
        PIECE = "piece", "Piece"
        FORFAIT = "forfait", "Au forfait"
        KG = "kg", "Kilogramme"
        UNITE = "unite", "Unite"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="services"
    )
    name = models.CharField(max_length=150)
    description = models.TextField(blank=True)
    unit_price = models.DecimalField(max_digits=14, decimal_places=2)
    unit = models.CharField(max_length=10, choices=Unit.choices, default=Unit.UNITE)

    class Meta:
        ordering = ["name"]

    def __str__(self):
        return self.name
