from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as DjangoUserAdmin

from .models import User


@admin.register(User)
class UserAdmin(DjangoUserAdmin):
    list_display = ("email", "username", "phone", "is_staff", "is_active")
    search_fields = ("email", "username", "phone")
    ordering = ("email",)
    fieldsets = DjangoUserAdmin.fieldsets + (
        ("Informations DEVI PRO", {"fields": ("phone",)}),
    )
