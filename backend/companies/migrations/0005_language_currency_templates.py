from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("companies", "0004_seed_admin"),
    ]

    operations = [
        migrations.AddField(
            model_name="company",
            name="language",
            field=models.CharField(
                choices=[("fr", "Francais"), ("en", "English")],
                default="fr",
                max_length=8,
            ),
        ),
        migrations.AlterField(
            model_name="company",
            name="currency",
            field=models.CharField(
                choices=[
                    ("GNF", "Franc guineen"),
                    ("USD", "Dollar americain"),
                    ("EUR", "Euro"),
                    ("XOF", "Franc CFA"),
                    ("GBP", "Livre sterling"),
                    ("MAD", "Dirham marocain"),
                    ("CAD", "Dollar canadien"),
                    ("CHF", "Franc suisse"),
                ],
                default="GNF",
                max_length=3,
            ),
        ),
        migrations.AlterField(
            model_name="company",
            name="doc_shape",
            field=models.CharField(
                choices=[
                    ("classic", "Classique"),
                    ("rounded", "Arrondi"),
                    ("modern", "Bandeau"),
                    ("stripe", "Bande laterale"),
                    ("elegant", "Elegant"),
                    ("minimal", "Minimal"),
                    ("bold", "Contraste"),
                    ("frame", "Cadre"),
                    ("split", "Duo"),
                    ("stamp", "Cachet"),
                ],
                default="classic",
                max_length=12,
            ),
        ),
    ]
