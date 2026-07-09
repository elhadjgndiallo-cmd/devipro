from rest_framework.routers import DefaultRouter

from .views import InvoiceViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", InvoiceViewSet, basename="invoice")

urlpatterns = router.urls
