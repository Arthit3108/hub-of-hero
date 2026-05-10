# Hub of Heroes - Sample API

Sample Node.js application for the **Hub of Heroes** CI/CD pipeline project.

## Purpose

This is intentionally a **simple** application. The goal of this project is to demonstrate the CI/CD pipeline, infrastructure provisioning, and rollback mechanism — **not** application complexity. Data is stored in-memory and resets on each restart, which is acceptable because the focus is on DevOps tooling.

## Tech Stack

- **Runtime:** Node.js 20 LTS
- **Framework:** Express 4
- **Logging:** Pino (structured JSON logs)
- **Metrics:** prom-client (Prometheus format)
- **Testing:** Jest + Supertest
- **Linting:** ESLint

## Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | `/` | Welcome page with endpoint list |
| GET | `/api/heroes` | List all heroes |
| GET | `/api/heroes/:id` | Get hero by id |
| POST | `/api/heroes` | Create hero (body: `{name, power, team}`) |
| DELETE | `/api/heroes/:id` | Delete hero |
| GET | `/health` | Full health check (used by CD pipeline for rollback) |
| GET | `/health/live` | Liveness probe |
| GET | `/health/ready` | Readiness probe |
| GET | `/version` | Version info (proves rollback worked) |
| GET | `/metrics` | Prometheus scrape endpoint |

## Quick Start

```bash
# Install dependencies
npm install

# Run in dev mode (auto-reload)
npm run dev

# Run tests
npm test

# Run linter
npm run lint
```

The server starts on `http://localhost:3000`.

## Environment Variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `PORT` | `3000` | HTTP port |
| `NODE_ENV` | `development` | Environment name |
| `APP_VERSION` | `1.0.0` | Version string shown in `/version` and `/health` |
| `LOG_LEVEL` | `info` | Pino log level |
| `SIMULATE_FAILURE` | `false` | If `true`, `/health` returns 503 (used to demo rollback) |

Copy `.env.example` to `.env` to customize.

## Demo Rollback Scenario

The CD pipeline (built by Person B) uses `/health` to decide whether to roll back. To demonstrate rollback:

```bash
# Deploy a "broken" version
APP_VERSION=1.0.1 SIMULATE_FAILURE=true npm start

# In another terminal:
curl http://localhost:3000/health
# Returns 503 -> CD pipeline detects failure -> rolls back to 1.0.0
```

## Project Structure

```
src/
├── index.js              # Express setup + graceful shutdown
├── config/index.js       # Environment config
├── data/heroes.js        # In-memory data store
├── routes/               # Route handlers
└── middleware/           # Logger and metrics
tests/                    # Jest tests
```

## Why In-Memory Storage?

The Hub of Heroes project's grading rubric awards points for the CI/CD pipeline, infrastructure provisioning, and rollback mechanism — not for application data persistence. Adding a database would:

1. Increase rollback complexity (schema migration mismatch between versions)
2. Require additional infrastructure (DB container/VM) from the Infra team
3. Consume more of the limited Azure Free Tier resources
4. Distract from the project's core objective

In-memory storage keeps the focus where it belongs: on the DevOps pipeline.

## Notes for Team

- **Person A (Application & Build):** owns this folder and the CI workflow
- **Person B (Deploy & Reliability):** consumes the Docker image built by CI, owns the CD workflow and rollback script. The `SIMULATE_FAILURE` flag exists specifically to support rollback demos.
- **Team 3 (Monitoring):** scrapes `/metrics` and consumes structured logs from stdout
