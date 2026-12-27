from django.contrib.auth import get_user_model
from django.utils import timezone
from django.utils.dateparse import parse_date
from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response

from .models import Company
from .permissions import IsCompanyActive
from .serializers import CompanyAdminSerializer, CompanySerializer

User = get_user_model()


class IsAdminOrOwner(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        return request.user.is_staff or obj.user == request.user


class CompanyViewSet(viewsets.ModelViewSet):
    """
    /api/companies/me/        -> profil de l'entreprise de l'utilisateur connecte
    /api/companies/ (admin)   -> liste de toutes les entreprises (Espace Admin)
    /api/companies/{id}/suspend/  (admin)
    /api/companies/{id}/activate/ (admin)
    /api/companies/{id}/set_role/ (admin)
    """

    queryset = Company.objects.select_related("user").all().order_by("-created_at")
    permission_classes = [permissions.IsAuthenticated, IsAdminOrOwner, IsCompanyActive]
    parser_classes = [JSONParser, FormParser, MultiPartParser]

    def get_permissions(self):
        action = getattr(self, "action", None)
        # GET/POST profil (langue, devise, modeles) : tout compte connecte.
        if action in ("me", "save_me"):
            return [permissions.IsAuthenticated()]
        return super().get_permissions()

    def get_serializer_class(self):
        if self.request.user.is_staff:
            return CompanyAdminSerializer
        return CompanySerializer

    def get_queryset(self):
        Company.expire_overdue()
        qs = Company.objects.select_related("user").order_by("-created_at")
        if self.request.user.is_staff:
            return qs
        return qs.filter(user=self.request.user)

    @action(detail=False, methods=["get", "patch", "put", "post"])
    def me(self, request):
        company = Company.objects.select_related("user").get(user=request.user)
        company.expire_if_needed()
        if request.method == "GET":
            return Response(self.get_serializer(company).data)
        serializer = self.get_serializer(company, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)

    @action(detail=False, methods=["post"], url_path="me/save")
    def save_me(self, request):
        """POST /companies/me/save/ — evite PATCH, souvent bloque chez o2switch."""
        company = Company.objects.get(user=request.user)
        serializer = self.get_serializer(company, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)

    def destroy(self, request, *args, **kwargs):
        if not request.user.is_staff:
            return Response({"detail": "Action reservee aux administrateurs."}, status=403)
        company = self.get_object()
        target = company.user
        if target.pk == request.user.pk:
            return Response({"detail": "Vous ne pouvez pas supprimer votre propre compte."}, status=400)
        if target.is_staff:
            remaining = User.objects.filter(is_staff=True).exclude(pk=target.pk).count()
            if remaining < 1:
                return Response({"detail": "Impossible de supprimer le dernier administrateur."}, status=400)
        target.delete()
        return Response(status=204)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def suspend(self, request, pk=None):
        company = self.get_object()
        if company.user_id == request.user.id:
            return Response({"detail": "Vous ne pouvez pas suspendre votre propre compte."}, status=400)
        company.status = Company.Status.SUSPENDED
        company.save(update_fields=["status"])
        return Response(self.get_serializer(company).data)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def activate(self, request, pk=None):
        company = self.get_object()
        until_raw = request.data.get("active_until") or None
        until = parse_date(str(until_raw)) if until_raw else None
        if not until_raw or until is None:
            return Response({"detail": "Indiquez une date de fin d'activation."}, status=400)
        if until < timezone.localdate():
            return Response({"detail": "La date de fin doit etre aujourd'hui ou plus tard."}, status=400)
        company.status = Company.Status.ACTIVE
        company.active_until = until
        company.save(update_fields=["status", "active_until"])
        return Response(self.get_serializer(company).data)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def set_role(self, request, pk=None):
        company = self.get_object()
        is_staff = bool(request.data.get("is_staff"))
        target = company.user
        if target.pk == request.user.pk and not is_staff:
            return Response({"detail": "Vous ne pouvez pas retirer votre propre role admin."}, status=400)
        if target.is_staff and not is_staff:
            remaining = User.objects.filter(is_staff=True).exclude(pk=target.pk).count()
            if remaining < 1:
                return Response({"detail": "Impossible de retirer le dernier administrateur."}, status=400)
        target.is_staff = is_staff
        target.save(update_fields=["is_staff"])
        company.refresh_from_db()
        return Response(self.get_serializer(company).data)
