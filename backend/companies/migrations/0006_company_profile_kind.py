from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0005_language_currency_templates"),
    ]

    operations = [
        migrations.AddField(
            model_name="company",
            name="profile_kind",
            field=models.CharField(
                choices=[("prestataire", "Prestataire"), ("commercant", "Commercant")],
                default="prestataire",
                max_length=16,
            ),
        ),
    ]
