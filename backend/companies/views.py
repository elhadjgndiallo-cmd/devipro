from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import Company
from .serializers import CompanyAdminSerializer, CompanySerializer


class IsAdminOrOwner(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        return request.user.is_staff or obj.user == request.user


class CompanyViewSet(viewsets.ModelViewSet):
    """
    /api/companies/me/        -> profil de l'entreprise de l'utilisateur connecte
    /api/companies/ (admin)   -> liste de toutes les entreprises (Espace Admin)
    /api/companies/{id}/suspend/  (admin)
    /api/companies/{id}/activate/ (admin)
    """

    queryset = Company.objects.all().order_by("-created_at")
    permission_classes = [permissions.IsAuthenticated, IsAdminOrOwner]

    def get_serializer_class(self):
        if self.request.user.is_staff:
            return CompanyAdminSerializer
        return CompanySerializer

    def get_queryset(self):
        if self.request.user.is_staff:
            return Company.objects.all().order_by("-created_at")
        return Company.objects.filter(user=self.request.user)

    @action(detail=False, methods=["get"])
    def me(self, request):
        company = Company.objects.get(user=request.user)
        return Response(self.get_serializer(company).data)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def suspend(self, request, pk=None):
        company = self.get_object()
        company.status = Company.Status.SUSPENDED
        company.save()
        return Response(self.get_serializer(company).data)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def activate(self, request, pk=None):
        company = self.get_object()
        company.status = Company.Status.ACTIVE
        company.save()
        return Response(self.get_serializer(company).data)
