from rest_framework.routers import DefaultRouter

from .views import CompanyViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", CompanyViewSet, basename="company")

urlpatterns = router.urls
