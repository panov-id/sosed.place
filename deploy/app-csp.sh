#!/usr/bin/env bash
# Prints the app's CSP header value (one line, no newline); empty when there is no app core to take it from.
#
#   app-csp.sh <stage-dir>        env: APP_CORE_DIR (default <repo>/.core), RELAY_API_URL
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CORE="${APP_CORE_DIR:-$ROOT_DIR/.core}"
SRC="$CORE/app/src/csp.ts"
[ -f "$SRC" ] || exit 0
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT
cp "$SRC" "$D/csp.ts"
RUN_NODE_MOUNT="$D" bash "$ROOT_DIR/deploy/run-node.sh" deploy/app-csp.mjs "$D/csp.ts"
