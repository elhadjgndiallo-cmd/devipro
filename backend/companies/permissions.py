from rest_framework.permissions import BasePermission

from .models import Company, company_of


class IsCompanyActive(BasePermission):
    """
    Les comptes non actives (en attente, suspendus, expires) ne peuvent pas
    utiliser les services. Les administrateurs passent toujours.
    """

    message = "Votre compte n'est pas encore activé. Contactez un administrateur."

    def has_permission(self, request, view):
        user = request.user
        if not user or not user.is_authenticated:
            return False
        if user.is_staff or user.is_superuser:
            return True
        company = company_of(user)
        if company is None:
            self.message = "Aucune entreprise n'est associée à ce compte."
            return False
        company.expire_if_needed()
        company.refresh_from_db(fields=["status", "active_until"])
        if company.is_usable():
            return True
        if company.status == company.Status.PENDING:
            self.message = (
                "Votre compte est en attente d'activation par un administrateur."
            )
        elif company.active_until:
            self.message = (
                "Votre accès a expiré. Contactez un administrateur pour le renouveler."
            )
        else:
            self.message = "Ce compte est suspendu. Contactez un administrateur."
        return False


class IsPrestataire(BasePermission):
    message = "Cet espace est réservé aux prestataires (devis et factures)."

    def has_permission(self, request, view):
        user = request.user
        if not user or not user.is_authenticated:
            return False
        if user.is_staff or user.is_superuser:
            return True
        company = company_of(user)
        return company is not None and company.profile_kind == Company.ProfileKind.PRESTATAIRE


class IsMerchant(BasePermission):
    message = "Cet espace est réservé aux commerçants (boutiques et stock)."

    def has_permission(self, request, view):
        user = request.user
        if not user or not user.is_authenticated:
            return False
        if user.is_staff or user.is_superuser:
            return True
        company = company_of(user)
        return company is not None and company.profile_kind == Company.ProfileKind.COMMERCANT
