# DnD Back — Django API

Бэкенд на Django 5: DRF, Channels (WebSocket), Postgres. Запуск в Docker.

## Стек

- Django 5, Django REST Framework, Django Channels
- Daphne (ASGI), WebSocket
- PostgreSQL

## Требования

- Docker и Docker Compose

## Запуск

```bash
cd back
docker compose up --build
```

Приложение: http://localhost:8888

- API root: http://localhost:8888/api/
- Админка: http://localhost:8888/django_admin/
- Health: http://localhost:8888/health/
- WebSocket: `ws://localhost:8888/ws/` (echo-consumer). **Авторизация только через заголовок `Authorization: Bearer <access_token>`.** Query-параметр `?token=...` не поддерживается.

При первом запуске создайте суперпользователя:

```bash
docker compose exec web python manage.py createsuperuser
```

### Авторизация (JWT)

- **POST** `/api/auth/token/` — логин (`username`, `password`) → `access` и `refresh` токены.
- **POST** `/api/auth/token/refresh/` — обновление access (и refresh при ротации).
- **GET** `/api/auth/me/` — текущий пользователь (требуется `Authorization: Bearer <access>`).

WebSocket: авторизация **только** через заголовок `Authorization: Bearer <access_token>`. Query `?token=...` не поддерживается. Без валидного токена соединение закрывается с кодом **4401**.

### Примеры (curl, wscat)

```bash
# 1. Получить access/refresh
curl -s -X POST http://localhost:8888/api/auth/token/ \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"YOUR_PASSWORD"}' | jq

# 2. Текущий пользователь
curl -s http://localhost:8888/api/auth/me/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" | jq

# 3. WebSocket с JWT (wscat)
wscat -c "ws://localhost:8888/ws/" -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

Без токена или с невалидным токеном WS-соединение закрывается с кодом **4401**.

## Тесты

```bash
pytest
# или: python -m pytest
```

Используется `app.settings_test` (SQLite, InMemoryChannelLayer). Перед тестами миграции применяются к тестовой БД автоматически.

## Переменные окружения

Скопируйте `.env.example` в `.env` и при необходимости измените значения:

```bash
cp .env.example .env
```

## CI/CD (GitLab) и деплой на прод (Debian)

Временная схема: тесты → rsync кода на сервер → `docker compose up -d --build` на сервере (без Registry).

**Переменные в GitLab** (Settings → CI/CD → Variables):

| Переменная        | Тип   | Описание                          |
|-------------------|-------|-----------------------------------|
| `PROD_HOST`       | Var   | Хост прод-сервера                 |
| `PROD_USER`       | Var   | Пользователь SSH                  |
| `SSH_PRIVATE_KEY` | Masked| Приватный ключ для SSH (или `PROD_SSH_KEY`) |
| `PROD_SSH_PORT`   | Var   | (опц.) Порт SSH, по умолчанию 22  |
| `PROD_APP_DIR`    | Var   | (опц.) Каталог на сервере, по умолчанию `/opt/dnd/back` |

На **прод-сервере**: Docker, Docker Compose, каталог приложения с `.env` (секреты). Код докатывается через rsync; `.env` не перезаписывается. Пуш в ветку по умолчанию запускает тесты и деплой.

## Запуск без Docker (локально)

```bash
python -m venv .venv
source .venv/bin/activate  # В Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

Запустите Postgres (например: `docker compose up db -d`), затем:

```bash
export POSTGRES_HOST=localhost
python manage.py migrate
python manage.py runserver
# или daphne для WebSocket: daphne -b 127.0.0.1 -p 8888 app.asgi:application
```
