"""
Script pour recréer la base de données devipro avec les bonnes permissions
À exécuter avec les credentials du superutilisateur (postgres)
"""
import psycopg2
from psycopg2.extensions import ISOLATION_LEVEL_AUTOCOMMIT

# Configuration de connexion (superutilisateur)
SUPERUSER_CONFIG = {
    'dbname': 'postgres',  # Se connecter à la base postgres pour créer/supprimer devipro
    'user': 'postgres',
    'password': 'Admin123',
    'host': 'localhost',
    'port': '5432'
}

DB_NAME = 'devipro'
DB_USER = 'devipro'
DB_PASSWORD = 'devipro'

def recreate_database():
    """Recrée la base de données avec les bonnes permissions"""
    try:
        print(f"🔑 Connexion à PostgreSQL en tant que {SUPERUSER_CONFIG['user']}...")
        conn = psycopg2.connect(**SUPERUSER_CONFIG)
        conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
        cursor = conn.cursor()
        
        print(f"✅ Connexion réussie!\n")
        
        # Vérifier si l'utilisateur existe
        cursor.execute(f"SELECT 1 FROM pg_roles WHERE rolname='{DB_USER}'")
        user_exists = cursor.fetchone()
        
        if not user_exists:
            print(f"👤 Création de l'utilisateur '{DB_USER}'...")
            cursor.execute(f"CREATE USER {DB_USER} WITH PASSWORD '{DB_PASSWORD}'")
            print(f"✅ Utilisateur créé!\n")
        else:
            print(f"👤 L'utilisateur '{DB_USER}' existe déjà.\n")
        
        # Vérifier si la base existe
        cursor.execute(f"SELECT 1 FROM pg_database WHERE datname='{DB_NAME}'")
        db_exists = cursor.fetchone()
        
        if db_exists:
            print(f"⚠️  La base de données '{DB_NAME}' existe déjà.")
            response = input(f"   Voulez-vous la SUPPRIMER et la recréer? (o/n): ")
            if response.lower() != 'o':
                print("Opération annulée.")
                return False
            
            # Fermer les connexions existantes
            print(f"\n🔌 Fermeture des connexions existantes...")
            cursor.execute(f"""
                SELECT pg_terminate_backend(pg_stat_activity.pid)
                FROM pg_stat_activity
                WHERE pg_stat_activity.datname = '{DB_NAME}'
                AND pid <> pg_backend_pid()
            """)
            
            # Supprimer la base
            print(f"🗑️  Suppression de la base '{DB_NAME}'...")
            cursor.execute(f"DROP DATABASE {DB_NAME}")
            print(f"✅ Base supprimée!\n")
        
        # Créer la base de données avec le bon propriétaire
        print(f"🏗️  Création de la base '{DB_NAME}' avec propriétaire '{DB_USER}'...")
        cursor.execute(f"CREATE DATABASE {DB_NAME} OWNER {DB_USER}")
        print(f"✅ Base créée!\n")
        
        # Se connecter à la nouvelle base pour configurer les permissions
        cursor.close()
        conn.close()
        
        conn = psycopg2.connect(
            dbname=DB_NAME,
            user=SUPERUSER_CONFIG['user'],
            password=SUPERUSER_CONFIG['password'],
            host=SUPERUSER_CONFIG['host'],
            port=SUPERUSER_CONFIG['port']
        )
        conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
        cursor = conn.cursor()
        
        print(f"🔧 Configuration des permissions...")
        
        # Donner tous les privilèges
        commands = [
            f"GRANT ALL PRIVILEGES ON DATABASE {DB_NAME} TO {DB_USER}",
            f"GRANT ALL PRIVILEGES ON SCHEMA public TO {DB_USER}",
            f"ALTER SCHEMA public OWNER TO {DB_USER}",
            f"GRANT CREATE ON SCHEMA public TO {DB_USER}",
        ]
        
        for cmd in commands:
            cursor.execute(cmd)
            print(f"  ✅ {cmd[:50]}...")
        
        cursor.close()
        conn.close()
        
        print(f"\n{'='*70}")
        print(f"✅ Base de données '{DB_NAME}' créée avec succès!")
        print(f"{'='*70}")
        print(f"\n📊 Configuration:")
        print(f"   Base de données: {DB_NAME}")
        print(f"   Utilisateur: {DB_USER}")
        print(f"   Mot de passe: {DB_PASSWORD}")
        print(f"   Propriétaire: {DB_USER}")
        print(f"\nVous pouvez maintenant exécuter: python manage.py migrate")
        
        return True
        
    except psycopg2.OperationalError as e:
        print(f"\n❌ Erreur de connexion:")
        print(f"   {e}")
        print(f"\n💡 Vérifiez:")
        print(f"   - Le mot de passe du superutilisateur 'postgres' dans ce script (ligne 13)")
        print(f"   - Que PostgreSQL est bien démarré")
        return False
        
    except Exception as e:
        print(f"\n❌ Erreur: {e}")
        import traceback
        traceback.print_exc()
        return False

if __name__ == "__main__":
    print("=" * 70)
    print("  Script de recréation de la base de données PostgreSQL")
    print("=" * 70)
    print(f"\n⚠️  ATTENTION: Ce script va recréer la base '{DB_NAME}'")
    print(f"    Toutes les données existantes seront PERDUES!\n")
    print(f"📝 Avant de continuer, vérifiez le mot de passe du superutilisateur")
    print(f"   dans le script (ligne 13): password='postgres'\n")
    
    response = input("Voulez-vous continuer? (o/n): ")
    if response.lower() == 'o':
        recreate_database()
    else:
        print("Opération annulée.")
