from django.contrib import admin

from .models import Company


@admin.register(Company)
class CompanyAdmin(admin.ModelAdmin):
    list_display = ("company_name", "user", "profile_kind", "status", "active_until", "currency", "created_at")
    list_filter = ("status", "profile_kind", "currency")
    search_fields = ("company_name", "user__email", "rccm_nif")
    actions = ["suspend_companies", "activate_companies"]

    @admin.action(description="Suspendre les entreprises selectionnees")
    def suspend_companies(self, request, queryset):
        queryset.update(status=Company.Status.SUSPENDED)

    @admin.action(description="Activer les entreprises selectionnees")
    def activate_companies(self, request, queryset):
        queryset.update(status=Company.Status.ACTIVE)
