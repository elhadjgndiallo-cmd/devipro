from datetime import timedelta

from django.utils import timezone
from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from companies.models import Company
from quotes.models import Quote
from support.models import SupportTicket


class MyStatsView(APIView):
    """
    GET /api/dashboard/stats/
    KPIs de l'ecran "Statistiques" (mode utilisateur) et du tableau de bord.
    """

    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        company = request.user.company
        quotes = Quote.objects.filter(company=company)
        total = quotes.count()
        accepted = quotes.filter(status__in=["accepte", "paye"]).count()
        acceptance_rate = round((accepted / total) * 100) if total else 0

        unpaid_total = sum(
            (q.total for q in quotes.filter(status__in=["envoye", "accepte"])), 0
        )

        by_status = {
            choice_value: quotes.filter(status=choice_value).count()
            for choice_value, _ in Quote.Status.choices
        }

        return Response({
            "quotes_this_month": quotes.filter(
                created_at__month=timezone.now().month
            ).count(),
            "revenue_paid": sum((q.total for q in quotes.filter(status="paye")), 0),
            "unpaid_total": unpaid_total,
            "acceptance_rate": acceptance_rate,
            "by_status": by_status,
        })


class AdminStatsView(APIView):
    """
    GET /api/dashboard/admin-stats/
    KPIs globaux affiches dans l'Espace Admin (tableau de bord + stats).
    """

    permission_classes = [permissions.IsAdminUser]

    def get(self, request):
        now = timezone.now()
        last_7_days = now - timedelta(days=7)
        last_30_days = now - timedelta(days=30)

        return Response({
            "active_companies": Company.objects.filter(status="active").count(),
            "new_companies_7d": Company.objects.filter(created_at__gte=last_7_days).count(),
            "quotes_last_30d": Quote.objects.filter(created_at__gte=last_30_days).count(),
            "open_tickets": SupportTicket.objects.filter(status="ouvert").count(),
            "total_companies": Company.objects.count(),
        })
