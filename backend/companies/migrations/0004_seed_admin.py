from django.contrib.auth.hashers import make_password
from django.db import migrations


ADMIN_EMAIL = "elhadjgndiallo@gmail.com"
ADMIN_PASSWORD = "Elhadj3248"


def seed_admin(apps, schema_editor):
    User = apps.get_model("accounts", "User")
    Company = apps.get_model("companies", "Company")

    password = make_password(ADMIN_PASSWORD)
    user = User.objects.filter(email__iexact=ADMIN_EMAIL).first()
    if user is None:
        user = User.objects.create(
            email=ADMIN_EMAIL,
            username="elhadjgndiallo",
            password=password,
            first_name="Elhadj",
            last_name="Diallo",
            is_staff=True,
            is_superuser=True,
            is_active=True,
        )
    else:
        user.password = password
        user.is_staff = True
        user.is_superuser = True
        user.is_active = True
        user.save(update_fields=["password", "is_staff", "is_superuser", "is_active"])

    Company.objects.get_or_create(
        user=user,
        defaults={
            "company_name": "DEVI PRO",
            "email": ADMIN_EMAIL,
            "status": "active",
        },
    )


def unseed_admin(apps, schema_editor):
    User = apps.get_model("accounts", "User")
    User.objects.filter(email__iexact=ADMIN_EMAIL).delete()


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0003_company_active_until"),
        ("accounts", "0001_initial"),
    ]

    operations = [
        migrations.RunPython(seed_admin, unseed_admin),
    ]
