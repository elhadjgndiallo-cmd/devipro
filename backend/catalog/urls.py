from rest_framework.routers import DefaultRouter

from .views import CatalogViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", CatalogViewSet, basename="catalog")

urlpatterns = router.urls
