from rest_framework import permissions, viewsets

from .models import Invoice
from .serializers import InvoiceSerializer


class InvoiceViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = InvoiceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return (
            Invoice.objects.filter(quote__company__user=self.request.user)
            .select_related("quote", "quote__client")
            .prefetch_related("quote__items", "payments")
        )
