from rest_framework import permissions, viewsets

from companies.permissions import IsCompanyActive, IsPrestataire

from .models import Service
from .serializers import ServiceSerializer


class ServiceViewSet(viewsets.ModelViewSet):
    serializer_class = ServiceSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]

    def get_queryset(self):
        return Service.objects.filter(company__user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)
