from rest_framework.routers import DefaultRouter

from .views import ServiceViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", ServiceViewSet, basename="catalog")

urlpatterns = router.urls
