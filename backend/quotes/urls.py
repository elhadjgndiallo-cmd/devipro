from rest_framework.routers import DefaultRouter

from .views import QuoteViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", QuoteViewSet, basename="quote")

urlpatterns = router.urls
