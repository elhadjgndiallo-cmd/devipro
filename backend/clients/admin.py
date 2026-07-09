from django.contrib import admin

from .models import Client


@admin.register(Client)
class ClientAdmin(admin.ModelAdmin):
    list_display = ("name", "company", "phone", "email")
    search_fields = ("name", "phone", "email", "company__company_name")
    list_filter = ("company",)
