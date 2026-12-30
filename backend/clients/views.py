from rest_framework import permissions, viewsets

from companies.permissions import IsCompanyActive, IsPrestataire

from .models import Client
from .serializers import ClientSerializer


class ClientViewSet(viewsets.ModelViewSet):
    serializer_class = ClientSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]
    search_fields = ["name", "phone", "email"]

    def get_queryset(self):
        return Client.objects.filter(company__user=self.request.user)

    def perform_create(self, serializer):
        company = self.request.user.company
        serializer.save(company=company)
