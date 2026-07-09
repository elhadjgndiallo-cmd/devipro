from rest_framework.routers import DefaultRouter

from .views import ClientViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", ClientViewSet, basename="client")

urlpatterns = router.urls
