from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import include, path, re_path
from django.views.static import serve

urlpatterns = [
    path("admin/", admin.site.urls),

    path("api/auth/", include("accounts.urls")),
    path("api/companies/", include("companies.urls")),
    path("api/clients/", include("clients.urls")),
    path("api/catalog/", include("catalog.urls")),
    path("api/quotes/", include("quotes.urls")),
    path("api/invoices/", include("invoices.urls")),
    path("api/payments/", include("payments.urls")),
    path("api/support/", include("support.urls")),
    path("api/dashboard/", include("dashboard.urls")),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
else:
    urlpatterns += [
        re_path(r"^media/(?P<path>.*)$", serve, {"document_root": settings.MEDIA_ROOT}),
    ]

admin.site.site_header = "DEVI PRO — Espace Admin"
admin.site.site_title = "DEVI PRO Admin"
admin.site.index_title = "Supervision de la plateforme"
