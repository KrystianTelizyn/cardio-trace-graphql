# cardio-trace-graphql

GraphQL service for the Cardio Trace platform, powered by Hasura. This repository owns GraphQL metadata (schema exposure, permissions, and API config) on top of the shared PostgreSQL database.

## Role

- **Read API layer** — serves GraphQL queries for platform clients over Hasura.
- **Metadata ownership** — version-controls table exposure and GraphQL configuration in `metadata/`.
- **Platform integration** — runs alongside backend and gateway in the Cardio Trace polyrepo, using the same PostgreSQL source.

## Tech Stack

- Hasura GraphQL Engine `v2.46.0` (`cli-migrations-v3` image)
- PostgreSQL 17 (for local development)
- Docker + Docker Compose
- Hasura CLI (for metadata export/apply workflow)

## Project Structure

```bash
metadata/               # Hasura metadata (tables, roles, API config)
migrations/             # Hasura migrations (currently not used)
seeds/                  # Seed data files (currently not used)
docker-compose.dev.yml  # Local PostgreSQL + GraphQL engine stack
Dockerfile              # Hasura image with embedded metadata
config.yaml             # Hasura CLI project configuration
Makefile                # Local run, metadata export, image publish helpers
```

## Getting Started

```bash
# Clone the repo
git clone git@github.com:KrystianTelizyn/cardio-trace-graphql.git
cd cardio-trace-graphql

# Start PostgreSQL + GraphQL engine
make compose-up
```

The GraphQL endpoint and console are available at `http://localhost:8080`.

Stop the local stack:

```bash
make compose-down
```

Follow service logs:

```bash
make compose-logs
```

## Environment

Local runtime variables are read from `.env`:

- `POSTGRES_DB`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `HASURA_GRAPHQL_DATABASE_URL`
- `HASURA_GRAPHQL_ENABLE_CONSOLE`
- `HASURA_GRAPHQL_DEV_MODE`
- `HASURA_GRAPHQL_ENABLED_LOG_TYPES`

For non-development environments, configure secrets and production-safe Hasura flags (for example, disable dev mode and set admin secret/JWT config according to your deployment policy).

## Metadata Workflow

Export metadata from a running Hasura instance:

```bash
make metadata-export
```

This target runs:

```bash
hasura metadata export
```

`config.yaml` is configured to use:

- endpoint: `http://localhost:8080`
- metadata directory: `metadata/`

## Docker Image

Build the local image:

```bash
make build-image
```

Tag and push to ECR:

```bash
make tag-image IMAGE_TAG=<tag>
make push-image IMAGE_TAG=<tag>
```

Authenticate with ECR first:

```bash
make login
```

## Current Metadata Scope

At the moment, the metadata includes `accounts` domain tables:

- `public.accounts_user`
- `public.accounts_tenant`
- `public.accounts_patientprofile`
- `public.accounts_doctorprofile`

## License

Proprietary — all rights reserved.
