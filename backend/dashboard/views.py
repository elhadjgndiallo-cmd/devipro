from datetime import timedelta
from decimal import Decimal

from django.utils import timezone
from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from companies.models import Company
from companies.permissions import IsCompanyActive, IsPrestataire
from invoices.models import Invoice
from quotes.models import Quote
from support.models import SupportTicket

_MONTHS_FR = [
    "Jan", "Fév", "Mar", "Avr", "Mai", "Juin",
    "Juil", "Août", "Sep", "Oct", "Nov", "Déc",
]


def _month_window(now, offset):
    """Debut / fin du mois a `offset` mois en arriere (0 = mois courant)."""
    year, month = now.year, now.month - offset
    while month <= 0:
        month += 12
        year -= 1
    start = now.replace(year=year, month=month, day=1, hour=0, minute=0, second=0, microsecond=0)
    if month == 12:
        end = start.replace(year=year + 1, month=1)
    else:
        end = start.replace(month=month + 1)
    return start, end


class MyStatsView(APIView):
    """
    GET /api/dashboard/stats/
    KPIs de l'ecran "Statistiques" (mode utilisateur) et du tableau de bord.
    """

    permission_classes = [permissions.IsAuthenticated, IsCompanyActive, IsPrestataire]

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

        quotes_list = list(quotes)
        months = []
        for i in range(5, -1, -1):
            start, end = _month_window(now, i)
            paid = [
                q for q in quotes_list
                if q.status == "paye" and start <= q.created_at < end
            ]
            months.append({
                "label": _MONTHS_FR[start.month - 1],
                "revenue": str(sum((q.total for q in paid), Decimal("0.00"))),
                "quotes": sum(1 for q in quotes_list if start <= q.created_at < end),
            })

        return Response({
            "quotes_this_month": quotes.filter(
                created_at__year=now.year,
                created_at__month=now.month,
            ).count(),
            "revenue_paid": str(sum((q.total for q in quotes.filter(status="paye")), Decimal("0.00"))),
            "unpaid_total": str(unpaid_invoices + unpaid_quotes),
            "acceptance_rate": acceptance_rate,
            "by_status": by_status,
            "months": months,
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

        months = []
        for i in range(5, -1, -1):
            start, end = _month_window(now, i)
            months.append({
                "label": _MONTHS_FR[start.month - 1],
                "new_companies": Company.objects.filter(
                    created_at__gte=start, created_at__lt=end
                ).count(),
                "quotes": Quote.objects.filter(
                    created_at__gte=start, created_at__lt=end
                ).count(),
            })

        quotes_this_month = months[-1]["quotes"] if months else 0
        quotes_prev_month = months[-2]["quotes"] if len(months) > 1 else 0
        if quotes_prev_month:
            growth = round((quotes_this_month - quotes_prev_month) * 100 / quotes_prev_month)
        else:
            growth = 100 if quotes_this_month else 0

        return Response({
            "active_companies": Company.objects.filter(status="active").count(),
            "pending_companies": Company.objects.filter(status="pending").count(),
            "suspended_companies": Company.objects.filter(status="suspended").count(),
            "new_companies_7d": Company.objects.filter(created_at__gte=last_7_days).count(),
            "quotes_last_30d": Quote.objects.filter(created_at__gte=last_30_days).count(),
            "quotes_this_month": quotes_this_month,
            "growth_percent": growth,
            "open_tickets": SupportTicket.objects.filter(status="ouvert").count(),
            "total_companies": Company.objects.count(),
            "months": months,
        })
