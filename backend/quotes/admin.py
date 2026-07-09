from django.contrib import admin

from .models import Quote, QuoteItem


class QuoteItemInline(admin.TabularInline):
    model = QuoteItem
    extra = 1


@admin.register(Quote)
class QuoteAdmin(admin.ModelAdmin):
    list_display = ("number", "company", "client", "status", "date", "total")
    list_filter = ("status", "company")
    search_fields = ("number", "client__name")
    inlines = [QuoteItemInline]
