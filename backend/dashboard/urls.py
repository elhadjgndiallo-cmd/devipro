from django.urls import path

from .views import AdminStatsView, MyStatsView

urlpatterns = [
    path("stats/", MyStatsView.as_view(), name="my-stats"),
    path("admin-stats/", AdminStatsView.as_view(), name="admin-stats"),
]
