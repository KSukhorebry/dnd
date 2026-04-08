"""
Настройки для локальной разработки.
"""
from config.settings.base import *  # noqa: F401, F403

DEBUG = True

# Упрощённая валидация паролей для разработки
AUTH_PASSWORD_VALIDATORS = []

# Логирование: входящие запросы в консоль
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "simple": {
            "format": "{levelname} {name}: {message}",
            "style": "{",
        },
    },
    "handlers": {
        "console": {
            "class": "logging.StreamHandler",
            "formatter": "simple",
        },
    },
    "loggers": {
        "app.core.middleware": {
            "level": "INFO",
            "handlers": ["console"],
        },
    },
}

# Логирование SQL-запросов (раскомментировать при необходимости)
# LOGGING["loggers"]["django.db.backends"] = {
#     "level": "DEBUG",
#     "handlers": ["console"],
# }
