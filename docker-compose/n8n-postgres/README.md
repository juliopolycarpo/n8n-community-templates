# n8n-postgres

Docker stack for n8n using PostgreSQL as the database. Suitable for production workloads and larger automation volumes.

## Features

- **Database**: PostgreSQL 16 (persistent volume)
- **Healthchecks**: Automatic container health monitoring
- **Resource Limits**: Configurable CPU and memory limits
- **Automatic pruning**: Cleanup of execution history
- **Task Runners**: Isolated code execution (security)
- **Logging**: Automatic log rotation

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
The script will prompt for `N8N_ENCRYPTION_KEY` and `POSTGRES_PASSWORD`.

### 3. Create the local files directory

```bash
mkdir -p local-files
```

### 5. Start the stack

```bash
docker compose up -d
```

### 6. Access n8n

Open in the browser: http://localhost:5678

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
| `TZ` | `America/Sao_Paulo` | Timezone |
| `N8N_DIAGNOSTICS_ENABLED` | `false` | Diagnostics/telemetry |
| `N8N_VERSION_NOTIFICATIONS_ENABLED` | `false` | Update notifications |
| `EXECUTIONS_DATA_MAX_AGE` | `168` | History retention (hours) |
| `N8N_MEMORY_LIMIT` | `2G` | Memory limit |
| `N8N_CPU_LIMIT` | `2.0` | CPU limit |

## Useful Commands

### Check status

```bash
docker compose ps
docker compose logs -f n8n
```

### Check container health

```bash
docker inspect --format='{{.State.Health.Status}}' n8n-app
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

### Backup PostgreSQL

```bash
# Backup database to a local file
mkdir -p backups

docker exec -t ${COMPOSE_PROJECT_NAME:-n8n}-postgres \
  pg_dump -U ${POSTGRES_USER:-n8n} ${POSTGRES_DB:-n8n} \
  > backups/n8n-postgres-$(date +%Y%m%d).sql
```

### Restore PostgreSQL

```bash
# Restore from a backup file
cat backups/n8n-postgres-YYYYMMDD.sql | \
  docker exec -i ${COMPOSE_PROJECT_NAME:-n8n}-postgres \
  psql -U ${POSTGRES_USER:-n8n} ${POSTGRES_DB:-n8n}
```

## File Structure

```
n8n-postgres/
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
| `n8n_data` | n8n data (credentials, config) |
| `./local-files` | Directory for workflow files |

## Troubleshooting

### Container restarting constantly

1. Check logs: `docker compose logs n8n`
2. Ensure `N8N_ENCRYPTION_KEY` is set in `.env`
3. Ensure `POSTGRES_PASSWORD` is set in `.env`
4. Check volume permissions

### "There was a problem loading init data"

If accessing via HTTP (not HTTPS):
- Ensure `N8N_SECURE_COOKIE=false` is in `.env`

## References

- [Official n8n documentation](https://docs.n8n.io/)
- [Docker Hub - n8n](https://hub.docker.com/r/n8nio/n8n)
- [n8n Community Forum](https://community.n8n.io/)
