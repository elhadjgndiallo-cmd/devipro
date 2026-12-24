from datetime import timedelta
from decimal import Decimal

from django.utils import timezone
from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from companies.models import Company
from companies.permissions import IsCompanyActive
from invoices.models import Invoice
from quotes.models import Quote
from support.models import SupportTicket


class MyStatsView(APIView):
    """
    GET /api/dashboard/stats/
    KPIs de l'ecran "Statistiques" (mode utilisateur) et du tableau de bord.
    """

    permission_classes = [permissions.IsAuthenticated, IsCompanyActive]

    def get(self, request):
        company = request.user.company
        quotes = Quote.objects.filter(company=company).prefetch_related("items")
        total = quotes.count()
        accepted = quotes.filter(status__in=["accepte", "paye"]).count()
        acceptance_rate = round((accepted / total) * 100) if total else 0

        now = timezone.now()
        invoices = Invoice.objects.filter(quote__company=company).prefetch_related(
            "payments", "quote__items"
        )
        unpaid_invoices = sum(
            (inv.balance_due for inv in invoices if inv.balance_due > 0),
            Decimal("0.00"),
        )
        invoiced_ids = set(invoices.values_list("quote_id", flat=True))
        unpaid_quotes = sum(
            (
                q.total
                for q in quotes.filter(status__in=["envoye", "accepte"])
                if q.id not in invoiced_ids
            ),
            Decimal("0.00"),
        )

        by_status = {
            choice_value: quotes.filter(status=choice_value).count()
            for choice_value, _ in Quote.Status.choices
        }

        return Response({
            "quotes_this_month": quotes.filter(
                created_at__year=now.year,
                created_at__month=now.month,
            ).count(),
            "revenue_paid": str(sum((q.total for q in quotes.filter(status="paye")), Decimal("0.00"))),
            "unpaid_total": str(unpaid_invoices + unpaid_quotes),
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
        Company.expire_overdue()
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
