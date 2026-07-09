"""
Script pour corriger les permissions de la base de données PostgreSQL
À exécuter avec les credentials du superutilisateur (postgres)
"""
import psycopg2
from psycopg2 import sql

# Configuration de connexion (superutilisateur)
import os

SUPERUSER_CONFIG = {
    'dbname': 'devipro',
    'user': 'postgres',  # Changez si nécessaire
    'password': os.environ.get('POSTGRES_PASSWORD', 'changeme'),  # Utilisez variable d'environnement
    'host': 'localhost',
    'port': '5432'
}

TARGET_USER = 'devipro'

def fix_permissions():
    """Corrige les permissions pour l'utilisateur devipro"""
    try:
        # Connexion en tant que superutilisateur
        print(f"🔑 Connexion en tant que {SUPERUSER_CONFIG['user']}...")
        conn = psycopg2.connect(**SUPERUSER_CONFIG)
        conn.autocommit = True
        cursor = conn.cursor()
        
        print(f"✅ Connexion réussie!")
        print(f"\n🔧 Application des permissions pour l'utilisateur '{TARGET_USER}'...\n")
        
        # Liste des commandes SQL à exécuter
        commands = [
            # Donner tous les privilèges sur la base de données
            f"GRANT ALL PRIVILEGES ON DATABASE devipro TO {TARGET_USER}",
            
            # Donner tous les privilèges sur le schéma public
            f"GRANT ALL PRIVILEGES ON SCHEMA public TO {TARGET_USER}",
            
            # Donner les privilèges de création
            f"GRANT CREATE ON SCHEMA public TO {TARGET_USER}",
            
            # Donner les privilèges sur toutes les tables existantes
            f"GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO {TARGET_USER}",
            
            # Donner les privilèges sur toutes les séquences
            f"GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO {TARGET_USER}",
            
            # Définir les privilèges par défaut pour les futures tables
            f"ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO {TARGET_USER}",
            
            # Définir les privilèges par défaut pour les futures séquences
            f"ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO {TARGET_USER}",
            
            # Rendre devipro propriétaire du schéma public
            f"ALTER SCHEMA public OWNER TO {TARGET_USER}",
        ]
        
        # Exécuter chaque commande
        for i, cmd in enumerate(commands, 1):
            try:
                cursor.execute(cmd)
                print(f"  ✅ [{i}/{len(commands)}] {cmd[:60]}...")
            except Exception as e:
                print(f"  ⚠️  [{i}/{len(commands)}] Erreur: {e}")
        
        # Vérifier les privilèges
        cursor.execute("""
            SELECT schema_name, schema_owner 
            FROM information_schema.schemata 
            WHERE schema_name = 'public'
        """)
        result = cursor.fetchone()
        
        print(f"\n📊 Propriétaire du schéma 'public': {result[1]}")
        
        cursor.close()
        conn.close()
        
        print("\n✅ Permissions corrigées avec succès!")
        print("\nVous pouvez maintenant exécuter: python manage.py migrate")
        return True
        
    except psycopg2.OperationalError as e:
        print(f"\n❌ Erreur de connexion:")
        print(f"   {e}")
        print(f"\n💡 Vérifiez:")
        print(f"   - Le mot de passe du superutilisateur 'postgres'")
        print(f"   - Que PostgreSQL est bien démarré")
        print(f"   - Les informations de connexion dans ce script")
        return False
        
    except Exception as e:
        print(f"\n❌ Erreur: {e}")
        return False

if __name__ == "__main__":
    print("=" * 70)
    print("  Script de correction des permissions PostgreSQL")
    print("=" * 70)
    print(f"\n⚠️  Ce script doit être exécuté avec les credentials du superutilisateur")
    print(f"    (par défaut: user='postgres')\n")
    
    response = input("Voulez-vous continuer? (o/n): ")
    if response.lower() == 'o':
        fix_permissions()
    else:
        print("Opération annulée.")
