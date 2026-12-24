# Fichier genere/utilise par cPanel. Ne pas s'importer lui-meme.
# Le vrai WSGI Django est dans devipro/wsgi.py
import os
import sys

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE_DIR)
os.chdir(BASE_DIR)

from devipro.wsgi import application  # noqa: F401
