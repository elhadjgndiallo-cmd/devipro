"""WSGI DEVI PRO — fichier de demarrage o2switch (pas passenger_wsgi.py)."""

import os
import sys

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if BASE_DIR not in sys.path:
    sys.path.insert(0, BASE_DIR)
os.chdir(BASE_DIR)

env_path = os.path.join(BASE_DIR, ".env")
if os.path.isfile(env_path):
    with open(env_path, encoding="utf-8") as env_file:
        for raw in env_file:
            line = raw.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "devipro.settings")

from django.core.wsgi import get_wsgi_application

application = get_wsgi_application()
