import uuid

from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    """
    Utilisateur de la plateforme DEVI PRO.

    - Un utilisateur "entreprise" (is_staff=False) possede une Company
      et gere ses propres devis/clients.
    - Un utilisateur "admin" (is_staff=True) accede au back-office
      (Espace Admin) pour superviser toutes les entreprises.
    """

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    phone = models.CharField(max_length=30, blank=True)
    email = models.EmailField(unique=True)

    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = ["username"]

    def __str__(self):
        return self.email

    @property
    def is_admin(self):
        return self.is_staff or self.is_superuser
