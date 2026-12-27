from rest_framework_simplejwt.authentication import JWTAuthentication

from .models import company_of


class ExpiringJWTAuthentication(JWTAuthentication):
    """À chaque requête, désactive le compte si la date de fin est dépassée."""

    def authenticate(self, request):
        result = super().authenticate(request)
        if result is None:
            return None
        user, token = result
        company = company_of(user)
        if company is not None:
            company.expire_if_needed()
        return result
