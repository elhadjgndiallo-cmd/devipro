from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0002_company_branding"),
    ]

    operations = [
        migrations.AddField(
            model_name="company",
            name="active_until",
            field=models.DateField(blank=True, null=True),
        ),
    ]
