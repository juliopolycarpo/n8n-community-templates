#!/usr/bin/env sh
set -eu

stack_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
env_example="$stack_dir/.env.example"
env_file="$stack_dir/.env"

fail() { printf '%s\n' "$*" >&2; exit 1; }

is_interactive() { [ -t 0 ]; }

prompt_with_default() {
  result="$2"
  if is_interactive; then
    printf "%s" "$1"
    IFS= read -r input && [ -n "$input" ] && result="$input"
  fi
  printf "%s" "$result"
}

prompt_yes_no() {
  result="$2"
  if is_interactive; then
    printf "%s" "$1"
    if IFS= read -r input; then
      case "$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')" in
        y|yes) result="true" ;; n|no) result="false" ;;
      esac
    fi
  fi
  printf "%s" "$result"
}

ensure_file() { [ -f "$1" ] || fail "Required file not found: $1"; }

set_env_value() {
  key="$1" value="$2" file="$3"
  tmp_file="$(mktemp)"
  awk -v k="$key" -v v="$value" '
    BEGIN { found=0 }
    $0 ~ "^"k"=" { print k"="v; found=1; next }
    { print }
    END { if (!found) print k"="v }
  ' "$file" > "$tmp_file"
  mv "$tmp_file" "$file"
}

build_webhook_url() {
  proto="$1" host="$2" port="$3"
  default_port="80"; [ "$proto" = "https" ] && default_port="443"
  if [ "$port" = "$default_port" ]; then
    printf '%s://%s' "$proto" "$host"
  else
    printf '%s://%s:%s' "$proto" "$host" "$port"
  fi
}

ensure_file "$env_example"

n8n_host="${N8N_HOST:-$(prompt_with_default "N8N host [localhost]: " "localhost")}"
n8n_protocol="${N8N_PROTOCOL:-$(prompt_with_default "N8N protocol (http/https) [http]: " "http")}"
n8n_port="${N8N_PORT:-$(prompt_with_default "N8N port [5678]: " "5678")}"
webhook_default="$(build_webhook_url "$n8n_protocol" "$n8n_host" "$n8n_port")"
webhook_url="${WEBHOOK_URL:-$(prompt_with_default "Webhook URL [$webhook_default]: " "$webhook_default")}"

secure_cookie_default="false"; [ "$n8n_protocol" = "https" ] && secure_cookie_default="true"
secure_cookie="${N8N_SECURE_COOKIE:-$(prompt_yes_no "Secure cookie? [${secure_cookie_default}] " "$secure_cookie_default")}"
telemetry_enabled="${N8N_DIAGNOSTICS_ENABLED:-$(prompt_yes_no "Enable diagnostics (telemetry)? [y/N] " "false")}"
version_notifications="${N8N_VERSION_NOTIFICATIONS_ENABLED:-false}"

encryption_key="${N8N_ENCRYPTION_KEY:-}"
[ -z "$encryption_key" ] && encryption_key="$(prompt_with_default "N8N encryption key: " "")"

postgres_password="${POSTGRES_PASSWORD:-}"
[ -z "$postgres_password" ] && postgres_password="$(prompt_with_default "Postgres password: " "")"

redis_password="${REDIS_PASSWORD:-}"
[ -z "$redis_password" ] && redis_password="$(prompt_with_default "Redis password (leave empty for none): " "")"

[ -n "$encryption_key" ] || fail "N8N_ENCRYPTION_KEY is required."
[ -n "$postgres_password" ] || fail "POSTGRES_PASSWORD is required."

umask 077
cp "$env_example" "$env_file"

set_env_value "N8N_HOST" "$n8n_host" "$env_file"
set_env_value "N8N_PROTOCOL" "$n8n_protocol" "$env_file"
set_env_value "N8N_PORT" "$n8n_port" "$env_file"
set_env_value "WEBHOOK_URL" "$webhook_url" "$env_file"
set_env_value "N8N_SECURE_COOKIE" "$secure_cookie" "$env_file"
set_env_value "N8N_ENCRYPTION_KEY" "$encryption_key" "$env_file"
set_env_value "N8N_DIAGNOSTICS_ENABLED" "$telemetry_enabled" "$env_file"
set_env_value "N8N_VERSION_NOTIFICATIONS_ENABLED" "$version_notifications" "$env_file"
set_env_value "POSTGRES_PASSWORD" "$postgres_password" "$env_file"
set_env_value "REDIS_PASSWORD" "$redis_password" "$env_file"

printf '%s\n' "Wrote .env to $env_file"
