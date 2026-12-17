# Architecture

## Environments

| Environment | Location | Branch | Deploy |
|-------------|----------|--------|--------|
| Local | developer machine | any | `docker compose up -d` |
| Staging | Hetzner VPS 2.31.225.126 | `dev` | auto on push |
| Prod | TBD | `main` | TBD |

## Traffic Flow

    Client -> Traefik (443, Let's Encrypt) -> frontend / backend / media
                                              |           |          |
                                              v           v          v
                                           Nginx     API server   Silo (S3)

## Services

| Service | Image | Purpose |
|---------|-------|---------|
| postgres | postgis/postgis:18-3.7 | Geo queries (PostGIS) |
| redis | redis:8.2 | Cache, sessions |
| minio | pgsty/silo:RELEASE.2026-10-26 | S3-compatible storage |
| traefik | traefik:v3.7 | Reverse proxy, HTTPS |
| prometheus | prom/prometheus:v2.55.1 | Metrics collection |
| grafana | grafana/grafana:11.3.0 | Dashboards |
| node-exporter | prom/node-exporter:v1.8.2 | Host metrics |

## CI/CD

    feature/* --PR--> CI (validate compose, secrets check) --> merge to dev
                                                                  |
                                                          Deploy Staging (SSH)
                                                                  |
                                                       PR dev -> main
                                                                  |
                                                                  v
                                                          Deploy Prod (TBD)

## Backups

    cron 03:00 daily -> pg_dump -> /opt/partyatlas/backups/db_YYYYMMDD.sql.gz
    retention: 7 days
