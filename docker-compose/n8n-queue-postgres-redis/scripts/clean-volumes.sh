#!/usr/bin/env sh
set -eu

stack_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
compose_file="$stack_dir/docker-compose.yml"

fail() { printf '%s\n' "$*" >&2; exit 1; }

is_interactive() { [ -t 0 ]; }

ensure_command() { command -v "$1" >/dev/null 2>&1 || fail "$1 not found in PATH."; }

ensure_file() { [ -f "$1" ] || fail "docker-compose.yml not found at: $stack_dir"; }

confirm_volume_removal() {
  [ "${FORCE:-}" = "1" ] && return 0
  is_interactive || fail "FORCE=1 required to run without a TTY."
  printf "This will remove the named volumes for this stack (%s). Continue? [y/N] " "$stack_dir" >&2
  IFS= read -r answer || fail "Input not available."
  case "$answer" in
    y|Y|yes|YES) ;; *) fail "Canceled." ;;
  esac
}

ensure_command docker
ensure_file "$compose_file"
confirm_volume_removal

cd "$stack_dir"
docker compose -f "$compose_file" down -v
