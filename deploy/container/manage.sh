#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.yml"
COMPOSE_ENV_FILE="$SCRIPT_DIR/compose.env"

if [[ ! -f "$COMPOSE_ENV_FILE" ]]; then
  echo "compose env not found: $COMPOSE_ENV_FILE" >&2
  echo "run install-wizard.sh first" >&2
  exit 2
fi

action="${1:-status}"

case "$action" in
  start)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" up -d
    ;;
  stop)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" down
    ;;
  restart)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" restart
    ;;
  status)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" ps
    ;;
  logs)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" logs -f
    ;;
  pull)
    docker compose --env-file "$COMPOSE_ENV_FILE" -f "$COMPOSE_FILE" pull
    ;;
  *)
    echo "usage: $0 {start|stop|restart|status|logs|pull}" >&2
    exit 2
    ;;
esac
