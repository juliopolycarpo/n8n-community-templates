# n8n-sqlite

Docker stack for n8n using SQLite as the database. Ideal for development, testing, and small automation workloads.

## Features

- **Database**: SQLite (no external dependencies)
- **Healthcheck**: Automatic container health monitoring
- **Resource Limits**: Configurable CPU and memory limits
- **Automatic pruning**: Automatic cleanup of execution history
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
The script will prompt for `N8N_ENCRYPTION_KEY`.

### 3. Create the local files directory

```bash
mkdir -p local-files
```

### 4. Start the stack

```bash
docker compose up -d
```

### 5. Access n8n

Open in the browser: http://localhost:5678

## Configuration

### Required Variables

| Variable | Description |
|----------|-------------|
| `N8N_ENCRYPTION_KEY` | Encryption key for credentials. **Never lose this key!** |

### Optional Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `N8N_VERSION` | `2.6.3` | n8n image version |
| `N8N_HOST` | `localhost` | Access host |
| `N8N_PORT` | `5678` | Access port |
| `N8N_PROTOCOL` | `http` | Protocol (http/https) |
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

### Backup data

```bash
# Stop the container before backup
docker compose stop

# Create volume backup
docker run --rm -v n8n_data:/data -v $(pwd):/backup alpine \
  tar czf /backup/n8n-backup-$(date +%Y%m%d).tar.gz -C /data .

# Restart
docker compose start
```

### Restore data

```bash
# Stop the container
docker compose stop

# Restore backup
docker run --rm -v n8n_data:/data -v $(pwd):/backup alpine \
  sh -c "rm -rf /data/* && tar xzf /backup/n8n-backup-YYYYMMDD.tar.gz -C /data"

# Restart
docker compose start
```

## File Structure

```
n8n-sqlite/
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
| `n8n_data` | n8n data (SQLite DB, credentials, config) |
| `./local-files` | Directory for workflow files |

## Limitations

- **No Queue Mode**: For high concurrency, use `n8n-postgres` or `n8n-queue-postgres-redis`
- **Single instance**: SQLite does not allow multiple concurrent instances
- **Performance**: For I/O-heavy workflows, consider PostgreSQL

## Troubleshooting

### Container restarting constantly

1. Check logs: `docker compose logs n8n`
2. Ensure `N8N_ENCRYPTION_KEY` is set in `.env`
3. Check volume permissions

### "There was a problem loading init data"

If accessing via HTTP (not HTTPS):
- Ensure `N8N_SECURE_COOKIE=false` is in `.env`

### Insufficient memory

1. Increase `N8N_MEMORY_LIMIT` in `.env`
2. Reduce `EXECUTIONS_DATA_MAX_AGE` to keep less history

### Database too large

1. Automatic pruning should resolve this gradually
2. For immediate cleanup, reduce `EXECUTIONS_DATA_MAX_AGE`
3. Automatic VACUUM on startup reclaims space

## References

- [Official n8n documentation](https://docs.n8n.io/)
- [Docker Hub - n8n](https://hub.docker.com/r/n8nio/n8n)
- [n8n Community Forum](https://community.n8n.io/)
