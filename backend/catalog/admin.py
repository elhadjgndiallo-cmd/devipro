from django.contrib import admin

from .models import Service


@admin.register(Service)
class ServiceAdmin(admin.ModelAdmin):
    list_display = ("name", "company", "unit_price", "unit")
    list_filter = ("company", "unit")
    search_fields = ("name",)
