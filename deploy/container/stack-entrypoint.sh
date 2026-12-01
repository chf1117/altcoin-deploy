#!/usr/bin/env bash
set -euo pipefail

cd /app

mkdir -p data logs rules

if [[ -d /opt/default-rules ]]; then
  if [[ ! -f rules/engine_params.json ]]; then cp -a /opt/default-rules/. rules/; fi
  if [[ ! -f rules/entry_rules.json ]]; then cp -a /opt/default-rules/. rules/; fi
  if [[ ! -f rules/exit_rules.json ]]; then cp -a /opt/default-rules/. rules/; fi
fi

if [[ ! -f .env.local ]]; then
  touch .env.local
fi

STACK_SERVICE_MANAGER=process
export STACK_SERVICE_MANAGER

BIND_HOST="${STACK_BIND_HOST:-0.0.0.0}"
SIGNER_PORT="${STACK_SIGNER_PORT:-8788}"
EXECUTOR_PORT="${STACK_EXECUTOR_PORT:-8787}"
DB_PATH="${STACK_DB_PATH:-data/state.db}"
INTERVAL_MIN="${STACK_INTERVAL_MIN:-15}"
DISCOVERY_CHAINS="${STACK_DISCOVERY_CHAINS:-solana,robinhood,bsc,base,arbitrum,ethereum}"
ENTRY_PROFILE="${STACK_ENTRY_PROFILE:-normal}"
ORDER_USD="${STACK_ORDER_USD:-5}"
AUTH_TOKEN="${STACK_AUTH_TOKEN:-}"
SKIP_READINESS="${STACK_SKIP_READINESS:-1}"

if [[ -f data/runtime_pids_evm.txt ]]; then
  bash run_stop_stack_evm.sh --pid-file data/runtime_pids_evm.txt --db-path "$DB_PATH" --stop-wait-sec 5 || true
fi

start_cmd=(
  bash run_start_stack_evm.sh
  --env-file .env.local
  --bind-host "$BIND_HOST"
  --signer-port "$SIGNER_PORT"
  --executor-port "$EXECUTOR_PORT"
  --db-path "$DB_PATH"
  --interval-min "$INTERVAL_MIN"
  --discovery-chains "$DISCOVERY_CHAINS"
  --entry-profile "$ENTRY_PROFILE"
  --order-usd "$ORDER_USD"
)

if [[ -n "$AUTH_TOKEN" ]]; then
  start_cmd+=(--auth-token "$AUTH_TOKEN")
fi
if [[ "$SKIP_READINESS" == "1" ]]; then
  start_cmd+=(--skip-readiness)
fi

"${start_cmd[@]}"

cleanup() {
  bash run_stop_stack_evm.sh --pid-file data/runtime_pids_evm.txt --db-path "$DB_PATH" --stop-wait-sec 20 || true
  exit 0
}

trap cleanup SIGTERM SIGINT

touch logs/engine.log logs/executor.log logs/signer.log logs/ops_health.log logs/ops_supervisor.log
tail -F logs/engine.log logs/executor.log logs/signer.log logs/ops_health.log logs/ops_supervisor.log &
TAIL_PID=$!
wait "$TAIL_PID"
