from rest_framework.routers import DefaultRouter

from .views import PaymentViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", PaymentViewSet, basename="payment")

urlpatterns = router.urls
