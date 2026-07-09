from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from invoices.models import Invoice

from .models import Quote
from .serializers import QuoteSerializer


class QuoteViewSet(viewsets.ModelViewSet):
    """
    /api/quotes/{id}/convert_to_invoice/  -> transforme un devis accepte en facture
    /api/quotes/{id}/mark_paid/           -> marque le devis comme paye
    """

    serializer_class = QuoteSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Quote.objects.filter(company__user=self.request.user)

    @action(detail=True, methods=["post"])
    def convert_to_invoice(self, request, pk=None):
        quote = self.get_object()
        invoice, _ = Invoice.objects.get_or_create(
            quote=quote, defaults={"total": quote.total}
        )
        quote.status = Quote.Status.ACCEPTED
        quote.save()
        from invoices.serializers import InvoiceSerializer

        return Response(InvoiceSerializer(invoice).data)

    @action(detail=True, methods=["post"])
    def mark_paid(self, request, pk=None):
        quote = self.get_object()
        quote.status = Quote.Status.PAID
        quote.save()
        return Response(self.get_serializer(quote).data)
