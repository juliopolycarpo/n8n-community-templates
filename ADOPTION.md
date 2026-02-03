# Adoption Guide

Use this guide to apply the templates and stacks from this repository to another n8n project.

## 1) Copy community files

Copy the `.github/` directory to your target repository to include:
- Issue and pull request templates
- Code of Conduct, Security policy, Support policy
- Release notes configuration

## 2) Copy the stack you need

Pick a stack from `docker-compose/` and copy it into your repo (recommended path: `docker-compose/<stack>`). Each stack already includes a `README.md` and helper scripts.

## 3) Update placeholders

> **Note:** This repository is already configured for its maintainer. The table below shows what to replace when adopting these templates in your own project.

Search and replace these placeholders in your copy:

| File | Placeholder | Replace with |
|------|-------------|--------------|
| `ISSUE_TEMPLATE/config.yml` | `USERNAME/REPO` | Your GitHub `username/repo` |
| `CODE_OF_CONDUCT.md` | `[INSERT CONTACT METHOD]` | Your contact email |
| `CODEOWNERS` | `@username` | Your GitHub username |

## 4) Review configuration defaults

Open `.env.example` for the chosen stack and decide if you need to customize:
- `N8N_HOST`, `N8N_PROTOCOL`, `WEBHOOK_URL`
- Resource limits and pruning
- Database/Redis versions

## 5) Validate locally

From the stack folder:

```bash
./scripts/generate-env.sh

docker compose -f docker-compose.yml config --quiet
```

## 6) Keep in sync

When updating this repository, re-apply changes to your target repo, or consider adding it as a git submodule and syncing on release tags.
