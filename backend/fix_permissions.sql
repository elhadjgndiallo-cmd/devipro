-- Script pour corriger les permissions de l'utilisateur devipro
-- À exécuter en tant que superutilisateur PostgreSQL (postgres)

-- Se connecter à la base devipro
\c devipro

-- Donner tous les privilèges sur la base de données
GRANT ALL PRIVILEGES ON DATABASE devipro TO devipro;

-- Donner tous les privilèges sur le schéma public
GRANT ALL PRIVILEGES ON SCHEMA public TO devipro;

-- Donner les privilèges de création dans le schéma public
GRANT CREATE ON SCHEMA public TO devipro;

-- Donner les privilèges sur toutes les tables existantes (si il y en a)
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO devipro;

-- Donner les privilèges sur toutes les séquences existantes
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO devipro;

-- Définir les privilèges par défaut pour les futures tables
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO devipro;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO devipro;

-- Rendre devipro propriétaire du schéma public (optionnel mais recommandé)
ALTER SCHEMA public OWNER TO devipro;

-- Afficher les privilèges
\dn+ public
