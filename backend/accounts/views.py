from django.contrib.auth import get_user_model
from rest_framework import generics, permissions, status
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView
from rest_framework_simplejwt.exceptions import TokenError
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenObtainPairView

from .serializers import DeviProTokenObtainPairSerializer, RegisterSerializer, UserSerializer

User = get_user_model()


class RegisterView(generics.CreateAPIView):
    """
    POST /api/auth/register/  -> cree un compte + une Company associee.

    Throttle scope "auth" (voir settings.REST_FRAMEWORK) : limite les
    tentatives de creation de compte automatisees / abusives.
    """

    queryset = User.objects.all()
    serializer_class = RegisterSerializer
    permission_classes = [permissions.AllowAny]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "auth"


class LoginView(TokenObtainPairView):
    """
    POST /api/auth/login/

    Meme throttle scope "auth" que register : protection anti brute-force
    sur les mots de passe (5 tentatives / minute / IP par defaut).
    """

    serializer_class = DeviProTokenObtainPairSerializer
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "auth"


class LogoutView(APIView):
    """
    POST /api/auth/logout/  body: {"refresh": "<refresh_token>"}

    Revoque (blacklist) le refresh token cote serveur : indispensable pour
    qu'une deconnexion soit reelle et pas seulement cote client (sinon un
    token vole reste utilisable jusqu'a expiration meme apres "logout").
    """

    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        refresh = request.data.get("refresh")
        if not refresh:
            raise ValidationError({"refresh": "Ce champ est requis."})
        try:
            token = RefreshToken(refresh)
            token.blacklist()
        except TokenError:
            raise ValidationError({"refresh": "Token invalide ou deja revoque."})
        return Response(status=status.HTTP_205_RESET_CONTENT)


class MeView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/auth/me/  -> profil de l'utilisateur connecte."""

    serializer_class = UserSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        return User.objects.select_related("company").get(pk=self.request.user.pk)
