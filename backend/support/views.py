from rest_framework import permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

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
    http_method_names = ["get", "post", "head", "options"]

    def get_queryset(self):
        qs = SupportTicket.objects.select_related("company")
        mine = self.request.query_params.get("mine") == "1"
        if self.request.user.is_staff and not mine:
            return qs.all()
        return qs.filter(company__user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(
            company=self.request.user.company,
            status=SupportTicket.Status.OPEN,
        )

    def update(self, request, *args, **kwargs):
        return Response({"detail": "Utilisez /resolve/ pour clore un signalement."}, status=405)

    def partial_update(self, request, *args, **kwargs):
        return self.update(request, *args, **kwargs)

    def destroy(self, request, *args, **kwargs):
        if not request.user.is_staff:
            return Response({"detail": "Action reservee aux administrateurs."}, status=403)
        return super().destroy(request, *args, **kwargs)

    @action(detail=True, methods=["post"], permission_classes=[permissions.IsAdminUser])
    def resolve(self, request, pk=None):
        ticket = self.get_object()
        ticket.status = SupportTicket.Status.RESOLVED
        ticket.save(update_fields=["status"])
        return Response(self.get_serializer(ticket).data)
