from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("quotes", "0003_quote_kind"),
    ]

    operations = [
        migrations.AddField(
            model_name="quote",
            name="offer_title",
            field=models.CharField(blank=True, max_length=255),
        ),
        migrations.AddField(
            model_name="quote",
            name="offer_sections",
            field=models.JSONField(blank=True, default=list),
        ),
        migrations.AddField(
            model_name="quoteitem",
            name="label",
            field=models.CharField(blank=True, max_length=150),
        ),
        migrations.AddField(
            model_name="quoteitem",
            name="unit",
            field=models.CharField(blank=True, max_length=40),
        ),
        migrations.AlterField(
            model_name="quoteitem",
            name="description",
            field=models.TextField(blank=True),
        ),
    ]
