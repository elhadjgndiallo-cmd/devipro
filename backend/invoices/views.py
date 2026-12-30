from rest_framework import permissions, viewsets

from companies.permissions import IsCompanyActive, IsPrestataire

from .models import Invoice
from .serializers import InvoiceSerializer


class InvoiceViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = InvoiceSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]

    def get_queryset(self):
        return (
            Invoice.objects.filter(quote__company__user=self.request.user)
            .select_related("quote", "quote__client")
            .prefetch_related("quote__items", "payments")
        )
