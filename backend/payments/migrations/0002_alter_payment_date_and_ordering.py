from django.db import migrations, models
from django.utils import timezone


class Migration(migrations.Migration):

    dependencies = [
        ("payments", "0001_initial"),
    ]

    operations = [
        migrations.AlterModelOptions(
            name="payment",
            options={"ordering": ["-date", "-id"]},
        ),
        migrations.AlterField(
            model_name="payment",
            name="date",
            field=models.DateField(default=timezone.localdate),
        ),
    ]
