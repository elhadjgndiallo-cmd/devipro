from rest_framework import serializers

from .models import Client


class ClientSerializer(serializers.ModelSerializer):
    class Meta:
        model = Client
        fields = ["id", "name", "business_name", "phone", "email", "address", "created_at"]
        read_only_fields = ["id", "created_at"]
        extra_kwargs = {
            "email": {"required": False, "allow_blank": True},
            "business_name": {"required": False, "allow_blank": True},
            "phone": {"required": False, "allow_blank": True},
            "address": {"required": False, "allow_blank": True},
        }
