#!/usr/bin/env bash
# Build the app core (public repo panov-id/xor.ad, checked out to APP_CORE_DIR) into <STAGE>/app/.
#
#   build-app-core.sh <stage-dir>
#
# Env:
#   APP_CORE_DIR          checkout of xor.ad (default: <repo>/.core). No directory — the step is skipped, the landing ships as before
#   APP_PREBUILT_DIR      a ready dist: the build is skipped, the dist is only copied (local check of the copy/manifest logic)
#   APP_ROUTER_FILE       router.ts to read the routes from when APP_CORE_DIR has none (with APP_PREBUILT_DIR)
#   RELAY_API_URL         node origin → VITE_NODE_URL (trailing / cut)
#   RELAY_PUBLISHABLE_KEY → VITE_API_KEY. Empty stops the deploy: without it the build falls back to the stand's key
#
# Beside <stage>/app/index.html it puts a copy per top-level route (<stage>/app/<route>/index.html): the zone has no
# SPA fallback for a sub-path, and a deep link /app/feed/ must answer with the app.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="${1:?usage: build-app-core.sh <stage-dir>}"
CORE="${APP_CORE_DIR:-$ROOT_DIR/.core}"

if [ -z "${APP_PREBUILT_DIR:-}" ] && [ ! -d "$CORE" ]; then
  echo "== app core: no $CORE — step skipped, the landing ships without /app/" >&2
  exit 0
fi

if [ -n "${APP_PREBUILT_DIR:-}" ]; then
  [ -f "$APP_PREBUILT_DIR/index.html" ] || { echo "app core: no index.html in APP_PREBUILT_DIR=$APP_PREBUILT_DIR" >&2; exit 1; }
  DIST="$APP_PREBUILT_DIR"
  echo "== app core: APP_PREBUILT_DIR=$DIST — build skipped"
else
  : "${RELAY_API_URL:?}"
  [ -n "${RELAY_PUBLISHABLE_KEY:-}" ] || { echo "app core: RELAY_PUBLISHABLE_KEY is empty — the build would ship the stand key" >&2; exit 1; }
  for p in app depth/core depth/web-platform depth/ink/locales depth/package.json depth/package-lock.json \
           web/src/locales web/src/geo/cities.json; do
    [ -e "$CORE/$p" ] || { echo "app core: $CORE/$p is missing" >&2; exit 1; }
  done
  W="$(mktemp -d)"
  trap 'rm -rf "$W"' EXIT
  # Same layout as the repo: vite.config.ts reaches ../depth and ../web through its aliases.
  mkdir -p "$W/app" "$W/depth/ink" "$W/web/src/geo"
  tar -C "$CORE/app" --exclude=node_modules -cf - . | tar -C "$W/app" -xf -
  cp -r "$CORE/depth/core" "$CORE/depth/web-platform" "$W/depth/"
  cp -r "$CORE/depth/ink/locales" "$W/depth/ink/"
  cp "$CORE/depth/package.json" "$CORE/depth/package-lock.json" "$W/depth/"
  cp -r "$CORE/web/src/locales" "$W/web/src/"
  cp "$CORE/web/src/geo/cities.json" "$W/web/src/geo/"
  echo "== app core: npm ci"
  npm ci --no-audit --no-fund --prefix "$W/depth" >"$W/npm-depth.log" 2>&1 || { tail -n 20 "$W/npm-depth.log" >&2; exit 1; }
  npm ci --no-audit --no-fund --prefix "$W/app" >"$W/npm-app.log" 2>&1 || { tail -n 20 "$W/npm-app.log" >&2; exit 1; }
  echo "== app core: vite build (APP_BASE=/app/, node ${RELAY_API_URL%/})"
  APP_BASE=/app/ VITE_NODE_URL="${RELAY_API_URL%/}" VITE_API_KEY="$RELAY_PUBLISHABLE_KEY" \
    "$W/app/node_modules/.bin/vite" build "$W/app" --outDir "$W/dist" --emptyOutDir >"$W/vite.log" 2>&1 \
    || { tail -n 30 "$W/vite.log" >&2; exit 1; }
  DIST="$W/dist"
fi

mkdir -p "$STAGE/app"
cp -R "$DIST/." "$STAGE/app/"

# Top-level route segments come from the core's own router (ROUTES in app/src/router.ts), not a list kept here.
ROUTER="$CORE/app/src/router.ts"
[ -f "$ROUTER" ] || ROUTER="${APP_ROUTER_FILE:-}"
[ -f "$ROUTER" ] || { echo "app core: no router.ts ($CORE/app/src/router.ts; or APP_ROUTER_FILE) — cannot list the routes" >&2; exit 1; }
SEGMENTS="$(python3 - "$ROUTER" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
block = re.search(r"export const ROUTES[^=]*=\s*\{(.*?)\n\};", text, re.S)
if not block:
    sys.exit("no ROUTES block in router.ts")
seen = []
for path in re.findall(r':\s*"(/[^"]*)"', block.group(1)):
    seg = path.strip("/").split("/")[0]
    if seg and seg not in seen:
        seen.append(seg)
if not seen:
    sys.exit("ROUTES has no segments")
print("\n".join(seen))
PYEOF
)"
n=0
while IFS= read -r seg; do
  [ -n "$seg" ] || continue
  mkdir -p "$STAGE/app/$seg"
  cp "$STAGE/app/index.html" "$STAGE/app/$seg/index.html"
  n=$((n + 1))
done <<< "$SEGMENTS"
echo "== app core: $STAGE/app/ ready, $n route copies of index.html"
