from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("quotes", "0002_quote_number_per_company"),
    ]

    operations = [
        migrations.AddField(
            model_name="quote",
            name="kind",
            field=models.CharField(
                choices=[("devis", "Devis"), ("offre", "Offre")],
                default="devis",
                max_length=8,
            ),
        ),
    ]
