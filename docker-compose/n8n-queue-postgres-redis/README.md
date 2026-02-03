# n8n-queue-postgres-redis

Queue-mode stack for n8n with PostgreSQL and Redis. Designed for higher throughput with separated main, webhook, and worker services.

## Features

- **Queue mode**: Main + Webhook + Worker processes
- **Database**: PostgreSQL 16 (persistent volume)
- **Queue**: Redis 7 (persistent volume)
- **Healthchecks**: Automatic container health monitoring
- **Resource Limits**: Configurable CPU and memory limits
- **Automatic pruning**: Cleanup of execution history
- **Task Runners**: Isolated code execution (security)
- **Logging**: Automatic log rotation

## Architecture

```mermaid
graph LR
    subgraph External
        Client[Client/Browser]
        RP[Reverse Proxy]
    end

    subgraph "Docker Compose Stack"
        Main[n8n-main<br/>UI + API + Triggers]
        Webhook[n8n-webhook<br/>Webhook Handler]
        Worker[n8n-worker<br/>Workflow Executor]
        PG[(PostgreSQL)]
        Redis[(Redis)]
    end

    Client --> RP
    RP -->|UI/API| Main
    RP -->|/webhook/*| Webhook
    Main --> PG
    Main --> Redis
    Webhook --> Redis
    Worker --> PG
    Redis -->|Jobs| Worker
```

**Data Flow:**
1. **Main** process handles UI, API, and scheduled triggers
2. **Webhook** process receives external webhook calls
3. Both push workflow executions to **Redis** queue
4. **Worker** processes pull jobs from Redis and execute workflows
5. All processes share **PostgreSQL** for data persistence

## Requirements

- Docker Engine 20.10+
- Docker Compose v2.0+

## Quick Start

### 1. Generate an encryption key

```bash
# Linux/macOS
openssl rand -base64 32

# Copy the result to N8N_ENCRYPTION_KEY in .env
```

### 2. Create the configuration file

```bash
./scripts/generate-env.sh
# or: cp .env.example .env
```
The script will prompt for `N8N_ENCRYPTION_KEY`, `POSTGRES_PASSWORD`, and optional `REDIS_PASSWORD`.

### 3. Create the local files directory

```bash
mkdir -p local-files
```

### 6. Start the stack

```bash
docker compose up -d
```

### 7. Access n8n

Open in the browser: http://localhost:5678

## Important: Routing Webhooks

This stack separates the **main** and **webhook** processes. If you use a reverse proxy, route:

- **UI / API** → `n8n-main`
- **/webhook** and **/webhook-test** → `n8n-webhook`

If you do not separate the traffic, webhooks may not work correctly.

## Configuration

### Required Variables

| Variable | Description |
|----------|-------------|
| `N8N_ENCRYPTION_KEY` | Encryption key for credentials. **Never lose this key!** |
| `POSTGRES_PASSWORD` | PostgreSQL password (required for startup) |

### Optional Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `N8N_VERSION` | `2.6.3` | n8n image version |
| `N8N_HOST` | `localhost` | Access host |
| `N8N_PORT` | `5678` | Access port |
| `N8N_PROTOCOL` | `http` | Protocol (http/https) |
| `WEBHOOK_URL` | `http://localhost:5678` | External webhook URL |
| `REDIS_PASSWORD` | empty | Enable Redis authentication |
| `QUEUE_BULL_REDIS_DB` | `0` | Redis database index |
| `TZ` | `America/Sao_Paulo` | Timezone |
| `N8N_DIAGNOSTICS_ENABLED` | `false` | Diagnostics/telemetry |
| `N8N_VERSION_NOTIFICATIONS_ENABLED` | `false` | Update notifications |
| `EXECUTIONS_DATA_MAX_AGE` | `168` | History retention (hours) |
| `N8N_MEMORY_LIMIT` | `2G` | Memory limit |
| `N8N_CPU_LIMIT` | `2.0` | CPU limit |

## Scaling Workers

To increase throughput, scale workers:

```bash
docker compose up -d --scale n8n-worker=2
```

## Useful Commands

### Check status

```bash
docker compose ps
docker compose logs -f n8n-main
```

### Check container health

```bash
docker inspect --format='{{.State.Health.Status}}' n8n-main
```

### Restart

```bash
docker compose restart
```

### Stop

```bash
docker compose down
```

### Update version

```bash
# Edit N8N_VERSION in .env, then:
docker compose pull
docker compose up -d
```

### Regenerate .env

```bash
./scripts/generate-env.sh
```

### Remove volumes

```bash
# Use FORCE=1 for non-interactive environments
./scripts/clean-volumes.sh
```

## File Structure

```
n8n-queue-postgres-redis/
├── docker-compose.yml    # Service configuration
├── .env.example          # Variables template
├── .env                  # Environment variables (create)
├── local-files/          # Files accessible by workflows (create)
├── scripts/              # Helper scripts
│   ├── generate-env.sh
│   └── clean-volumes.sh
└── README.md             # This documentation
```

## Volumes

| Volume | Description |
|--------|-------------|
| `postgres_data` | PostgreSQL data |
| `redis_data` | Redis data (AOF enabled) |
| `n8n_data` | n8n data (credentials, config) |
| `./local-files` | Directory for workflow files |

## Troubleshooting

### Webhooks not triggering

1. Ensure your reverse proxy routes `/webhook` and `/webhook-test` to `n8n-webhook`.
2. Verify `WEBHOOK_URL` matches your public URL.

### "There was a problem loading init data"

If accessing via HTTP (not HTTPS):
- Ensure `N8N_SECURE_COOKIE=false` is in `.env`

## References

- [Official n8n documentation](https://docs.n8n.io/)
- [Docker Hub - n8n](https://hub.docker.com/r/n8nio/n8n)
- [n8n Community Forum](https://community.n8n.io/)
