from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.http import JsonResponse
from django.urls import include, path, re_path
from django.views.static import serve


def health(_request):
    from companies.models import Company

    Company.expire_overdue()
    return JsonResponse({"ok": True})

# Routes API sans le prefixe /api.
# En local : /api/auth/...  (runserver)
# Sur o2switch : Application URL = /api  -> Passenger retire /api,
# donc PATH_INFO = /auth/...  (sans le prefixe).
api_urlpatterns = [
    path("health/", health),
    path("auth/", include("accounts.urls")),
    path("companies/", include("companies.urls")),
    path("clients/", include("clients.urls")),
    path("catalog/", include("catalog.urls")),
    path("quotes/", include("quotes.urls")),
    path("invoices/", include("invoices.urls")),
    path("payments/", include("payments.urls")),
    path("support/", include("support.urls")),
    path("dashboard/", include("dashboard.urls")),
    path("shops/", include("shops.urls")),
]

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include(api_urlpatterns)),
    path("", include(api_urlpatterns)),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
else:
    urlpatterns += [
        re_path(
            r"^(?:api/)?media/(?P<path>.*)$",
            serve,
            {"document_root": settings.MEDIA_ROOT},
        ),
    ]

admin.site.site_header = "DEVI PRO — Espace Admin"
admin.site.site_title = "DEVI PRO Admin"
admin.site.index_title = "Supervision de la plateforme"
