from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("quotes", "0001_initial"),
    ]

    operations = [
        migrations.AlterField(
            model_name="quote",
            name="number",
            field=models.CharField(editable=False, max_length=30),
        ),
        migrations.AddConstraint(
            model_name="quote",
            constraint=models.UniqueConstraint(
                fields=("company", "number"),
                name="uniq_quote_number_per_company",
            ),
        ),
    ]
