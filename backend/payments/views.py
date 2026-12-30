from rest_framework import permissions, viewsets

from companies.permissions import IsCompanyActive, IsPrestataire

from .models import Payment
from .serializers import PaymentSerializer


class PaymentViewSet(viewsets.ModelViewSet):
    serializer_class = PaymentSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]

    def get_queryset(self):
        return Payment.objects.filter(
            invoice__quote__company__user=self.request.user
        ).select_related("invoice", "invoice__quote")
