import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0006_company_profile_kind"),
        ("shops", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="company",
            name="selected_shop",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.SET_NULL,
                related_name="+",
                to="shops.shop",
            ),
        ),
    ]
