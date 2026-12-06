#!/usr/bin/env bash
# Runs the real app against the real backend with a throwaway database.
# Needs flutter, and python with backend/requirements.lock installed
# (uses backend/venv or backend/.venv if present, or set PYTHON).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [[ -z "${PYTHON:-}" ]]; then
  PYTHON=python3
  for venv in backend/venv backend/.venv; do
    if [[ -x "$venv/bin/python" ]]; then PYTHON="$venv/bin/python"; break; fi
  done
fi

tmp=$(mktemp -d)
server=""
cleanup() {
  if [[ -n "$server" ]]; then
    kill "$server" 2>/dev/null || true
    wait "$server" 2>/dev/null || true
  fi
  rm -rf "$tmp"
}
trap cleanup EXIT

export E2E_PORT
E2E_PORT=$("$PYTHON" -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')

# Explicit (even empty) values also override a local backend/.env
DATABASE_URL="sqlite:///$tmp/e2e.db" \
SECRET_KEY="e2e-only-secret-key-not-for-production" \
ENCRYPTION_KEYS="e2e:$("$PYTHON" -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')" \
ENVIRONMENT="" OPENAI_API_KEY="" DATA_API_URL="" \
  "$PYTHON" tool/e2e_backend.py >"$tmp/server.log" 2>&1 &
server=$!

ready=false
for _ in $(seq 60); do
  if curl -fs "http://127.0.0.1:$E2E_PORT/health" >/dev/null; then ready=true; break; fi
  kill -0 "$server" 2>/dev/null || break
  sleep 0.5
done
if [[ "$ready" != true ]]; then
  echo "Backend did not start:" >&2
  cat "$tmp/server.log" >&2
  exit 1
fi

if ! flutter test \
  --dart-define=USE_API=true \
  --dart-define=API_BASE_URL="http://127.0.0.1:$E2E_PORT/api" \
  testing/e2e/app_backend_test.dart; then
  echo "--- backend log ---" >&2
  cat "$tmp/server.log" >&2
  exit 1
fi
