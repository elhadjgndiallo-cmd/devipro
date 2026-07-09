from rest_framework.routers import DefaultRouter

from .views import SupportTicketViewSet

router = DefaultRouter()
router.include_format_suffixes = False
router.register("", SupportTicketViewSet, basename="ticket")

urlpatterns = router.urls
