import uuid

from django.db import models


class SupportTicket(models.Model):
    """Signalement envoye par une entreprise (ecran Admin > Support)."""

    class Status(models.TextChoices):
        OPEN = "ouvert", "Ouvert"
        RESOLVED = "resolu", "Resolu"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey(
        "companies.Company", on_delete=models.CASCADE, related_name="tickets"
    )
    subject = models.CharField(max_length=200)
    message = models.TextField(blank=True)
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.OPEN)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.subject
