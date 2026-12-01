#!/usr/bin/env bash
set -euo pipefail

ADMIN_CODE_DIR="${ADMIN_CODE_DIR:-/admin-code}"
ADMIN_BACKEND_ROOT="${ADMIN_BACKEND_ROOT:-/backend-runtime}"
ADMIN_DATA_DIR="${ADMIN_DATA_DIR:-/admin-state}"
ADMIN_HOST="${ADMIN_HOST:-0.0.0.0}"
ADMIN_PORT="${ADMIN_PORT:-8790}"

if [[ ! -d "$ADMIN_CODE_DIR" ]]; then
  echo "admin code directory not found: $ADMIN_CODE_DIR" >&2
  exit 2
fi

mkdir -p "$ADMIN_DATA_DIR"

if [[ ! -f "$ADMIN_DATA_DIR/admin_auth.json" ]]; then
  if [[ -n "${ADMIN_BOOTSTRAP_USERNAME:-}" && -n "${ADMIN_BOOTSTRAP_PASSWORD:-}" ]]; then
    (
      cd "$ADMIN_CODE_DIR"
      ADMIN_BACKEND_ROOT="$ADMIN_BACKEND_ROOT" ADMIN_DATA_DIR="$ADMIN_DATA_DIR" python - <<'PY'
from src.admin_server import security
import os

security.set_password(
    os.environ.get("ADMIN_BOOTSTRAP_USERNAME", "admin"),
    os.environ.get("ADMIN_BOOTSTRAP_PASSWORD", ""),
)
print("[ok] admin credentials bootstrapped")
PY
    )
  else
    echo "admin_auth.json missing and ADMIN_BOOTSTRAP_USERNAME/PASSWORD not provided" >&2
    exit 2
  fi
fi

cd "$ADMIN_CODE_DIR"
exec python run_admin_server.py \
  --host "$ADMIN_HOST" \
  --port "$ADMIN_PORT" \
  --backend-root "$ADMIN_BACKEND_ROOT" \
  --admin-data-dir "$ADMIN_DATA_DIR"
