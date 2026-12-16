# partyatlas

Nightlife aggregator for clubs, parties, and events. Geo-search, media catalog, CI/CD from day one.

Агрегатор ночной жизни: клубы, вечеринки, события. Геопоиск, медиа-каталог, CI/CD с первого дня.

---

## Stack / Стек

| Layer / Слой | Technology / Технология |
|--------------|-------------------------|
| Database / БД | PostgreSQL + PostGIS |
| Cache / Кэш | Redis |
| Object storage / Хранилище | MinIO/Silo (S3-compatible) |
| Reverse proxy | Traefik |
| CI/CD | GitHub Actions |
| Containers | Docker + Docker Compose |

---

## Quick Start / Быстрый старт

    cp infra/docker/.env.example infra/docker/.env
    # edit infra/docker/.env: set real passwords
    # отредактируй infra/docker/.env: задай реальные пароли
    docker compose -f infra/docker/docker-compose.yml up -d

Check services / Проверка сервисов:

    docker compose -f infra/docker/docker-compose.yml ps
    docker exec partyatlas-postgres psql -U partyatlas -d partyatlas -c "SELECT PostGIS_Version();"
    docker exec partyatlas-redis redis-cli ping
    curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9000/minio/health/live

---

## Structure / Структура

    partyatlas/
    ├── frontend/          # SPA / SSR frontend
    ├── backend/           # API server
    ├── infra/
    │   ├── docker/        # docker-compose.yml, .env.example
    │   ├── traefik/       # reverse proxy config
    │   └── scripts/       # helper scripts
    └── docs/              # architecture, decisions

---

## Branching / Ветвление

- `main` — production, protected, merge only via PR
- `dev` — staging, protected, merge only via PR
- `feature/*` — feature branches, PR into `dev`

---

## CI/CD

- On PR to `dev`/`main`: lint, build, test, compose validation
- On merge to `dev`: auto-deploy to Staging
- On merge to `main`: auto-deploy to Production (zero-downtime)

---

## Team / Команда

| Role / Роль | Responsibility / Ответственность |
|-------------|----------------------------------|
| DevOps | Infrastructure, CI/CD, staging/prod, monitoring |
| Frontend | UI, map integration, media gallery |
| Backend | API, geo-search, event catalog |
