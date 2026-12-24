from rest_framework import permissions, viewsets

from companies.permissions import IsCompanyActive

from .models import SupportTicket
from .serializers import SupportTicketSerializer


class SupportTicketViewSet(viewsets.ModelViewSet):
    """
    Entreprise: voit et cree ses propres signalements.
    Admin (is_staff): voit tous les signalements (Espace Admin > Support).
    """

    serializer_class = SupportTicketSerializer
    permission_classes = [permissions.IsAuthenticated, IsCompanyActive]

    def get_queryset(self):
        if self.request.user.is_staff:
            return SupportTicket.objects.all()
        return SupportTicket.objects.filter(company__user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)
