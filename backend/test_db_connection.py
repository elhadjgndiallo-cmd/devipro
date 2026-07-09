"""
Script de test de connexion à la base de données PostgreSQL
"""
import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'devipro.settings')
django.setup()

from django.db import connection
from django.core.exceptions import ImproperlyConfigured

def test_database_connection():
    """Teste la connexion à la base de données"""
    try:
        # Obtenir le curseur pour tester la connexion
        with connection.cursor() as cursor:
            cursor.execute("SELECT version();")
            db_version = cursor.fetchone()[0]
            
        print("✅ Connexion à la base de données réussie!")
        print(f"📊 Base de données: {connection.settings_dict['NAME']}")
        print(f"👤 Utilisateur: {connection.settings_dict['USER']}")
        print(f"🖥️  Hôte: {connection.settings_dict['HOST']}:{connection.settings_dict['PORT']}")
        print(f"🔧 Version PostgreSQL: {db_version}")
        
        return True
        
    except Exception as e:
        print(f"❌ Erreur de connexion à la base de données:")
        print(f"   {type(e).__name__}: {e}")
        return False

if __name__ == "__main__":
    test_database_connection()
