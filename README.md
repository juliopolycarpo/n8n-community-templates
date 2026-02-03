# n8n-community-templates

Community templates for n8n Docker deployments and GitHub repository standards.

## Available Stacks

Ready-to-use Docker Compose configurations for n8n:

| Stack | Description | Use Case |
|-------|-------------|----------|
| [n8n-sqlite](docker-compose/n8n-sqlite/) | Single container with SQLite | Development, testing, small workloads |
| [n8n-postgres](docker-compose/n8n-postgres/) | n8n + PostgreSQL | Production, larger data volumes |
| [n8n-queue-postgres-redis](docker-compose/n8n-queue-postgres-redis/) | Queue mode with separate processes | High throughput, horizontal scaling |

Each stack includes:
- `docker-compose.yml` - Service configuration
- `.env.example` - Environment variables template
- `scripts/` - Helper scripts (`generate-env.sh`, `clean-volumes.sh`)
- `README.md` - Setup and usage instructions

## Quick Start

```bash
# Choose a stack
cd docker-compose/n8n-sqlite

# Configure environment
./scripts/generate-env.sh
# or: cp .env.example .env

# Start
docker compose up -d
```

## Community Files

This repository also includes GitHub community health files:
- Code of Conduct
- Contributing guidelines
- Security policy
- Support information
- Issue and PR templates

## Adoption

See [ADOPTION.md](ADOPTION.md) for steps to apply these templates and stacks to another repository.

## License

MIT
