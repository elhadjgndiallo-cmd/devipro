from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from companies.permissions import IsCompanyActive, IsPrestataire
from invoices.models import Invoice

from .models import Quote
from .serializers import QuoteSerializer


class QuoteViewSet(viewsets.ModelViewSet):
    """
    /api/quotes/{id}/convert_to_invoice/  -> transforme un devis en facture
    /api/quotes/{id}/mark_paid/           -> marque un devis comme paye
    """

    serializer_class = QuoteSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]

    def get_queryset(self):
        return (
            Quote.objects.filter(company__user=self.request.user)
            .select_related("client", "invoice")
            .prefetch_related("items")
        )

    @action(detail=True, methods=["post"], url_path="save")
    def save_quote(self, request, pk=None):
        """POST /quotes/{id}/save/  — mise a jour (evite PATCH, souvent bloque chez o2switch)."""
        quote = self.get_object()
        serializer = self.get_serializer(quote, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)

    @action(detail=True, methods=["post"])
    def convert_to_invoice(self, request, pk=None):
        quote = self.get_object()
        if quote.status == Quote.Status.REFUSED:
            return Response(
                {"detail": "Un document refusé ne peut pas être transformé en facture."},
                status=status.HTTP_400_BAD_REQUEST,
            )
        invoice, created = Invoice.objects.get_or_create(
            quote=quote, defaults={"total": quote.total}
        )
        if created and quote.status != Quote.Status.PAID:
            quote.status = Quote.Status.ACCEPTED
            quote.save(update_fields=["status"])
        from invoices.serializers import InvoiceSerializer

        invoice = Invoice.objects.select_related("quote", "quote__client").prefetch_related(
            "quote__items", "payments"
        ).get(pk=invoice.pk)
        return Response(InvoiceSerializer(invoice, context={"request": request}).data)

    @action(detail=True, methods=["post"])
    def mark_paid(self, request, pk=None):
        quote = self.get_object()
        quote.status = Quote.Status.PAID
        quote.save(update_fields=["status"])
        return Response(self.get_serializer(quote).data)
