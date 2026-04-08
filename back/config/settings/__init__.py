"""
Авто-выбор настроек по DJANGO_ENV.
По умолчанию — local.
"""
import os

env = os.environ.get("DJANGO_ENV", "local")

if env == "production":
    from config.settings.production import *  # noqa: F401, F403
else:
    from config.settings.local import *  # noqa: F401, F403
