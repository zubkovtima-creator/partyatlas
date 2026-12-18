# partyatlas

Nightlife aggregator for clubs, parties, and events. Geo-search, media catalog, CI/CD from day one.

Агрегатор ночной жизни: клубы, вечеринки, события. Геопоиск, медиа-каталог, CI/CD с первого дня.

---

## Stack / Стек

| Layer | Technology |
|-------|------------|
| Database | PostgreSQL + PostGIS |
| Cache | Redis |
| Object storage | Silo (S3-compatible, MinIO fork) |
| Reverse proxy | Traefik v3.7 + Let's Encrypt |
| CI/CD | GitHub Actions |
| Monitoring | Prometheus + Grafana + Node Exporter |
| Containers | Docker + Docker Compose |

---

## Structure / Структура

    partyatlas/
    ├── frontend/          # SPA / SSR frontend
    ├── backend/           # API server
    ├── infra/
    │   ├── docker/        # local stack: postgres, redis, silo
    │   ├── traefik/       # reverse proxy + ACME
    │   ├── monitoring/    # prometheus + grafana + node-exporter
    │   └── scripts/       # backup.sh
    ├── docs/              # architecture, test plan, requests
    └── .github/workflows/ # ci.yml, deploy-staging.yml

---

## Roles / Роли

| Role | Owns |
|------|------|
| DevOps | infra, CI/CD, staging, monitoring, secrets, backups |
| Backend | API, PostGIS queries, event model |
| Frontend | UI, map, media gallery, API client |

---

## Developer Guide / Руководство разработчика

### 1. Prerequisites

- Ubuntu 24.04 (or 22.04)
- Docker Engine 24+ and Docker Compose plugin
- Git
- SSH key added to GitHub

Check:

    docker --version
    docker compose version
    git --version

### 2. Clone and start local stack

    git clone https://github.com/<owner>/partyatlas.git
    cd partyatlas
    git checkout dev
    cp infra/docker/.env.example infra/docker/.env
    # edit infra/docker/.env: set POSTGRES_PASSWORD, MINIO_ROOT_PASSWORD
    docker compose -f infra/docker/docker-compose.yml up -d

Verify:

    docker compose -f infra/docker/docker-compose.yml ps
    docker exec partyatlas-postgres psql -U partyatlas -d partyatlas -c "SELECT PostGIS_Version();"
    docker exec partyatlas-redis redis-cli ping
    curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9000/minio/health/live

Expected: three containers `healthy`, PostGIS version printed, `PONG`, `200`.

### 3. Stop and reset

    docker compose -f infra/docker/docker-compose.yml down
    # full reset (deletes volumes):
    docker compose -f infra/docker/docker-compose.yml down -v

### 4. Where secrets live

- Local: `infra/docker/.env` and `infra/monitoring/.env` — never committed (`.gitignore`).
- CI/CD: GitHub Secrets (`VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`).
- Server: `/opt/partyatlas/infra/docker/.env`, `/opt/partyatlas/infra/monitoring/.env`, `/opt/partyatlas/infra/traefik/letsencrypt/acme.json`.
- Never commit `.env`, `acme.json`, `letsencrypt/`, `backups/`.

### 5. Branch and PR workflow

    git checkout dev
    git pull origin dev
    git checkout -b feature/<name>
    # work
    git add <files>
    git commit -m "<type>: <what>"
    git push origin feature/<name>
    # open PR into dev on GitHub

Rules:
- `main` — production, protected, PR only.
- `dev` — staging, auto-deploy on push.
- `feature/*` — work branches.

### 6. CI checks on every PR

- `docker compose config --quiet`
- secret scan in `infra/**/*.yml`, `*.yaml`, `*.env.example`
- `.env` not tracked in git

Merge blocked if CI fails.

### 7. Connect to staging (Staging)

- URL: `https://staging.<VPS_IP>.nip.io` (current IP: `2.31.225.126`)
- Branch: `dev`
- Auto-deploy on push to `dev`

### 8. Monitoring access

Grafana and Prometheus are bound to `127.0.0.1` on the server. Access via SSH tunnel:

    ssh -i ~/.ssh/id_ed25519 -L 3000:127.0.0.1:3000 -L 9090:127.0.0.1:9090 root@2.31.225.126

Open `http://localhost:3000` (admin / password from `infra/monitoring/.env`).

---

## How the pipeline works (simple explanation)

1. You work on a `feature/*` branch, open a PR into `dev`.
2. GitHub Actions runs `CI`: checks compose syntax, scans for hardcoded secrets, verifies `.env` not in git.
3. If CI passes and PR is merged into `dev`, GitHub Actions runs `Deploy Staging`: connects to the VPS over SSH, pulls `dev`, runs `docker compose up -d`.
4. Containers on the VPS update without manual intervention.
5. Metrics go to Prometheus, dashboards in Grafana, alert rules notify the team if CPU/disk/service health degrades.
6. Merging `dev` into `main` is reserved for production (separate VPS, pending).

---

## DevOps: move to university repository

If the project must live in a university GitHub organization:

1. Create empty repository in the university org (no README).
2. Add remote:

        git remote add uni https://github.com/<uni-org>/partyatlas.git

3. Push all branches and tags:

        git push uni main
        git push uni dev
        git push uni --all
        git push uni --tags

4. In the university repo:
   - Settings → Branches: recreate protection rules for `main` and `dev`.
   - Settings → Secrets → Actions: re-add `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`.
   - Settings → Actions → General: allow workflows.
5. On the VPS, update the git remote in `/opt/partyatlas`:

        cd /opt/partyatlas
        git remote set-url origin https://github.com/<uni-org>/partyatlas.git

6. Optional: keep personal repo as mirror:

        git remote add mirror https://github.com/<personal>/partyatlas.git
        git push mirror dev

7. Verify CI and deploy still work after the remote change.

---

## Team / Команда

| Role | Responsibility |
|------|----------------|
| DevOps | Infrastructure, CI/CD, staging/prod, monitoring, secrets, backups |
| Frontend | UI, map integration, media gallery |
| Backend | API, geo-search, event catalog |
