from django.contrib import admin

from .models import SupportTicket


@admin.register(SupportTicket)
class SupportTicketAdmin(admin.ModelAdmin):
    list_display = ("subject", "company", "status", "created_at")
    list_filter = ("status",)
    actions = ["mark_resolved"]

    @admin.action(description="Marquer comme resolu")
    def mark_resolved(self, request, queryset):
        queryset.update(status=SupportTicket.Status.RESOLVED)
