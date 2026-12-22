from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="company",
            name="accent_color",
            field=models.CharField(default="#C68A1F", max_length=7),
        ),
        migrations.AddField(
            model_name="company",
            name="brand_color",
            field=models.CharField(default="#1B2A4A", max_length=7),
        ),
        migrations.AddField(
            model_name="company",
            name="doc_shape",
            field=models.CharField(
                choices=[
                    ("classic", "Classique"),
                    ("rounded", "Arrondi"),
                    ("modern", "Bandeau"),
                    ("stripe", "Bande laterale"),
                ],
                default="classic",
                max_length=12,
            ),
        ),
    ]
