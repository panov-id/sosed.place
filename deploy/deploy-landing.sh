#!/usr/bin/env bash
# Deploy this landing to a Bunny Storage Zone and purge its Pull Zone.
# Self-contained (no shared libs) so it runs standalone in CI.
#
# Required env:
#   BUNNY_STORAGE_ZONE       Storage Zone name
#   BUNNY_STORAGE_API_KEY    Storage Zone password
#   RELAY_API_URL            relay backend base for this environment (waitlist + client-error)
# Optional env:
#   RELAY_PUBLISHABLE_KEY    the relay API key naming this brand to the backend.
#                            Publishable by design — it ships inside config.js.
#                            Empty leaves the relay resolving the brand from the
#                            request host, which stops working once the relay
#                            environment sets REQUIRE_API_KEY=true
#   BUNNY_PULL_ZONE_ID       numeric Pull Zone ID (for cache purge)
#   BUNNY_API_KEY            account API key (purge; falls back to storage key)
#   SOURCE_TAG               waitlist source tag (default: sosed.place-landing)
#   LANDING_ENV              dev | uat | prod (default: dev). Only prod is crawlable;
#                            anything else gets a Disallow-all robots.txt and noindex
#   SEARCH_CONSOLE_TOKEN     Google Search Console verification token (prod only)
#   SITE_ORIGIN              absolute origin for canonical/hreflang/sitemap URLs
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT_DIR/landing"

: "${BUNNY_STORAGE_ZONE:?}"
: "${BUNNY_STORAGE_API_KEY:?}"
: "${RELAY_API_URL:?}"
SOURCE_TAG="${SOURCE_TAG:-sosed.place-landing}"

BASE_URL="https://storage.bunnycdn.com/${BUNNY_STORAGE_ZONE}"
PURGE_KEY="${BUNNY_API_KEY:-$BUNNY_STORAGE_API_KEY}"

mime_type() {
  case "$1" in
    *.html) echo "text/html; charset=utf-8" ;;
    *.js)   echo "application/javascript; charset=utf-8" ;;
    *.css)  echo "text/css; charset=utf-8" ;;
    *.json) echo "application/json; charset=utf-8" ;;
    *.svg)  echo "image/svg+xml" ;;
    *.png)  echo "image/png" ;;
    *.ico)  echo "image/x-icon" ;;
    *.woff2) echo "font/woff2" ;;
    *)      echo "application/octet-stream" ;;
  esac
}

# Stage a copy and inject the environment's config.js (the committed one is
# local same-origin; this points the form at the environment's relay backend).
# The revision the documents themselves declare. Both carry "**Last updated: N
# Month YYYY**" on their third line; the later of the two is what a visitor is
# told about, because either changing is a change to the agreement.
#
# Derived rather than kept by hand: a fourth place for a version number drifts
# from the documents on the first edit, and the drift is silent — the bar would
# announce a revision nobody made, or stay quiet about one somebody did.
legal_revision() {
  # The rules are one of the documents the bar is about: they say what a person
  # may post and what happens if they do not, and they changed on 13.08.2026 to
  # stop promising a check the chat does not get. Leaving them out meant the
  # documents could change while the bar said nothing.
  python3 - "$SRC/legal/terms_EN.md" "$SRC/legal/privacy_EN.md" \
           "$SRC/legal/community-guidelines_EN.md" <<'PYEOF'
import datetime, re, sys

MONTHS = {m: i for i, m in enumerate(
    ["january", "february", "march", "april", "may", "june", "july",
     "august", "september", "october", "november", "december"], start=1)}

latest = None
for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as handle:
        head = handle.read(2000)
    found = re.search(r"Last updated:\s*(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})", head)
    if not found:
        sys.exit(f"no 'Last updated' line in {path} — cannot derive the revision")
    day, month, year = found.groups()
    if month.lower() not in MONTHS:
        sys.exit(f"unknown month '{month}' in {path}")
    date = datetime.date(int(year), MONTHS[month.lower()], int(day))
    latest = date if latest is None or date > latest else latest

print(latest.isoformat())
PYEOF
}

# The pair a person's consent actually points at: a date **and** the digest of
# the text under it. The date alone is a line a human types, and it had already
# failed — the guidelines were edited on 27.08.2026 and went on announcing
# 13 August until 29.08.2026, because nothing was holding the header against the
# bytes. check-legal-revisions.py holds them, and it stops the deploy rather
# than shipping a document that misdates itself.
legal_manifest() {
  python3 "$ROOT_DIR/deploy/check-legal-revisions.py" >&2
  cat "$ROOT_DIR/deploy/legal-revisions.json"
}

LEGAL_REVISION="$(legal_revision)"
echo "== legal revision: ${LEGAL_REVISION}"
LEGAL_MANIFEST="$(legal_manifest)"

# The bar is the whole of Article 14(2) here — there is no account to mail — and
# both of its failure modes are invisible on the day they appear: markup nobody
# wires, or an edition somebody keeps by hand. Gate the deploy on it.
bash "$ROOT_DIR/deploy/run-node.sh" landing/check-legal-bar.mjs landing/index.html

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$SRC/." "$STAGE/"
cat > "$STAGE/config.js" <<EOF
// Generated at deploy time — ${SOURCE_TAG} → ${RELAY_API_URL}
window.__XOR_CONFIG__ = {
  apiUrl: "${RELAY_API_URL}",
  reportUrl: "${RELAY_REPORT_URL:-${RELAY_API_URL}}",
  publishableKey: "${RELAY_PUBLISHABLE_KEY:-}",
  alphaUrl: "${ALPHA_URL:-}",
  legalRevision: "${LEGAL_REVISION}",
  // Per document: the date it declares, the digest of its substance, and what a
  // change to it costs a person who already accepted — "required" sends them to
  // a consent screen before they can publish or open a chat. Since 2026-09-15 all
  // three documents are "required"; "silent" (re-record and only mark screen 15)
  // was the guidelines' value from 29.08.2026 until then. The node reads the same
  // file from /legal-manifest.json.
  legalDocuments: ${LEGAL_MANIFEST},
};
EOF

# The same manifest as a file of its own: the node needs it to decide whether an
# identity's accepted revision is still current, and reading config.js from a
# server means parsing JavaScript for a fact that is JSON.
printf '%s\n' "$LEGAL_MANIFEST" > "$STAGE/legal-manifest.json"

# Pre-render one page per language into the staging copy: the root becomes English and
# every other language gets its own folder, each with translated text already in the HTML
# and reciprocal hreflang. The sitemap is generated here too, replacing the placeholder.
SITE_ORIGIN="${SITE_ORIGIN:-https://sosed.place}" RUN_NODE_MOUNT="$STAGE" \
  bash "$ROOT_DIR/deploy/run-node.sh" landing/build-pages.mjs "$STAGE"
# What never ships, decided in one place. It used to be decided in two, and the
# half that was a hand-written list of five names drifted: by 2026-08-18 the
# directory held ten tools, and check-contrast.mjs, check-legal-consistency.mjs,
# find-dead-keys.mjs, verify-seo.mjs and test-security-headers.sh were being
# served from the production storefront, which nobody had decided to publish.
#
# A rule does not go stale when a file is added the way a list does. Nothing the
# markup loads is .mjs or .sh — the one mention of build-pages.mjs in index.html
# is a comment — and the service worker is sw.js, which this leaves alone. It
# runs after build-pages, which needs its own .mjs to still be here.
find "$STAGE" -maxdepth 1 -type f \( -name '*.mjs' -o -name '*.sh' \) -delete
rm -f "$STAGE"/SPEC_*.md "$STAGE"/*standalone* "$STAGE"/*.zip
rm -rf "$STAGE"/img-src

# Indexing is a production-only privilege. dev and uat serve the same landing from their
# own zones, so a crawlable copy there competes with production as a duplicate. An unset
# LANDING_ENV is deliberately treated as non-production: the safe default is invisible.
LANDING_ENV="${LANDING_ENV:-dev}"
if [ "$LANDING_ENV" = "prod" ]; then
  if [ -n "${SEARCH_CONSOLE_TOKEN:-}" ]; then
    # Language pages live in subfolders, generated a few lines above — they need the tag
    # just as much as the root does.
    for page in "$STAGE"/*.html "$STAGE"/*/index.html; do
      [ -f "$page" ] || continue
      sed -i "s#<meta charset=\"utf-8\">#<meta charset=\"utf-8\">\n<meta name=\"google-site-verification\" content=\"${SEARCH_CONSOLE_TOKEN}\">#" "$page"
    done
    echo "  Search Console verification tag injected."
  fi
else
  printf 'User-agent: *\nDisallow: /\n' > "$STAGE/robots.txt"
  rm -f "$STAGE/sitemap.xml"
  for page in "$STAGE"/*.html "$STAGE"/*/index.html; do
    [ -f "$page" ] || continue
    sed -i 's#<meta charset="utf-8">#<meta charset="utf-8">\n<meta name="robots" content="noindex, nofollow">#' "$page"
  done
  echo "  Environment '${LANDING_ENV}': crawling disabled, sitemap removed."
fi

# Bust the caches that must not outlive a deploy: the service worker, and the
# config.js reference inside every generated page. config.js is served with a
# long max-age like any .js file, so without a versioned address a returning
# visitor keeps whichever copy they already have — including one from before the
# publishable key existed.
BUILD=$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || date +%s)
if [ -f "$STAGE/sw.js" ]; then
  sed -i "s/__BUILD__/${BUILD}/g" "$STAGE/sw.js"
fi
# After the generator ran, so the language pages carry the same build id.
find "$STAGE" -name '*.html' -exec sed -i "s/__BUILD__/${BUILD}/g" {} +

# The app core (public xor.ad, checked out to .core by the workflow) goes into the same STAGE under app/, so the
# prune below keeps it as part of the deploy. Not for prod: the app is dev-only for now; WITH_APP_CORE=1 forces it.
if [ "$LANDING_ENV" != "prod" ] || [ "${WITH_APP_CORE:-}" = "1" ]; then
  bash "$ROOT_DIR/deploy/build-app-core.sh" "$STAGE"
fi

# Before a byte goes up: does the staged copy hold only what we meant to publish?
# Five of our own check scripts answered 200 on production for months because the
# landing ships whole and nothing held it against a list. The prune that runs
# after the upload removes what the build dropped and never questions what it
# kept — this does, and it stops rather than deletes: a new kind of file is a
# decision, not an accident to clean up.
python3 "$ROOT_DIR/deploy/check-shipped-files.py" "$STAGE" "$ROOT_DIR/deploy/landing-shipped.manifest"

echo "Deploying landing → Bunny zone '${BUNNY_STORAGE_ZONE}'"
# curl without --fail exits 0 on 401, 403 and 507, so this loop used to report a
# finished deploy over a zone that had rejected every byte. The failures are
# counted and named at the end rather than at the first one, and the run stops:
# what follows deletes files, and deleting after a half-finished upload is how a
# site disappears. Process substitution rather than a pipe, or the counter would
# live in a subshell and come back zero.
( cd "$STAGE"
  failed=0
  while IFS= read -r -d '' f; do
    rel="${f#./}"
    code="$(curl -sS -o /dev/null -w '%{http_code}' -X PUT \
      -H "AccessKey: ${BUNNY_STORAGE_API_KEY}" \
      -H "Content-Type: $(mime_type "$f")" \
      --data-binary "@${f}" \
      "${BASE_URL}/${rel}" || true)"
    case "$code" in
      2*) echo "  → /${rel}" ;;
      *)  echo "  ✗ /${rel} — HTTP ${code:-no response}"; failed=$((failed + 1)) ;;
    esac
  done < <(find . -type f -print0)
  [ "$failed" -eq 0 ] || {
    echo "${failed} file(s) did not upload — the zone is now half-updated." >&2
    exit 1
  }
)

# Uploading is only half of a deploy: until 2026-08-18 nothing was ever deleted,
# so a file dropped from the landing kept being served. It runs here because this
# is the one place where the directory compared against the zone is the directory
# that was just uploaded into it.
if [ "${SKIP_PRUNE:-}" = "1" ]; then
  echo "SKIP_PRUNE=1 — лишние файлы в зоне остаются как есть." >&2
else
  echo "Убираю из зоны то, чего нет в этой выкладке…"
  # Not fatal, and deliberately so: the prune runs after the upload, so a refusal
  # that stopped the run would leave the zone uploaded but the security headers
  # uncomputed and the cache unpurged — which is worse than leaving a stale file
  # behind. Loud, and the deploy carries on.
  if ! BUNNY_STORAGE_API_KEY="$BUNNY_STORAGE_API_KEY" \
       python3 "$ROOT_DIR/deploy/prune-storage-zone.py" "$BUNNY_STORAGE_ZONE" "$STAGE" --apply; then
    echo "  ⚠ уборка не выполнена — в зоне остаётся лишнее. Выкат продолжается." >&2
  fi
fi

# IndexNow: tell Bing and Yandex what changed instead of waiting to be crawled. The key is
# public by design — it is verified by fetching https://<host>/<key>.txt, which ships with
# the landing. Production only: the other environments are not indexable at all.
if [ "$LANDING_ENV" = "prod" ] && [ -f "$STAGE/sitemap.xml" ]; then
  INDEXNOW_KEY="8f4c1a7e93d6425bb0e2f5c8a1d73096"
  INDEXNOW_HOST="$(printf '%s' "${SITE_ORIGIN:-https://sosed.place}" | sed 's#^https\?://##; s#/.*##')"
  URL_LIST="$(grep -o '<loc>[^<]*</loc>' "$STAGE/sitemap.xml" | sed 's#</\?loc>##g' \
    | python3 -c 'import json,sys; print(json.dumps([line.strip() for line in sys.stdin if line.strip()]))')"
  echo "Pinging IndexNow for ${INDEXNOW_HOST}…"
  curl -sS -m 20 -X POST -H "Content-Type: application/json" \
    --data "{\"host\":\"${INDEXNOW_HOST}\",\"key\":\"${INDEXNOW_KEY}\",\"keyLocation\":\"https://${INDEXNOW_HOST}/${INDEXNOW_KEY}.txt\",\"urlList\":${URL_LIST}}" \
    -o /dev/null -w '  IndexNow responded %{http_code}\n' \
    "https://api.indexnow.org/indexnow" || echo "  IndexNow ping failed (not fatal)"
fi

# --- security headers --------------------------------------------------------
#
# Computed from the staged copy — the bytes about to be uploaded — and applied to
# the pull zone as one edge rule carrying every header. The policy names a sha256
# for each inline script, style block and style attribute, so a hand-kept list
# would go stale on the first markup edit; computing it here it cannot.
#
# The failure mode this guards against is specific: the header lives at the edge,
# a local server never sends it, so a wrong hash is a blank page in production and
# nowhere else. That is why this runs inside the deploy and not beside it.
# A way out when the builder itself is wrong. Rolling back by code fixes a policy
# that is wrong for these bytes; it does nothing when every version computes the
# same broken policy, and the page is then blank in production and fine
# everywhere else. SKIP_SECURITY_HEADERS=1 ships the files and purges without
# touching the rule; deploy/apply-edge-headers.py --remove (in xor.ad) takes an
# already-applied rule off a zone.
if [ "${SKIP_SECURITY_HEADERS:-}" = "1" ]; then
  echo "SKIP_SECURITY_HEADERS=1 — the policy is left exactly as it is on the zone." >&2
elif [ -n "${BUNNY_PULL_ZONE_ID:-}" ] && [ -n "${BUNNY_API_KEY:-}" ]; then
  APP_CSP=""
  if [ "$LANDING_ENV" != "prod" ] || [ "${WITH_APP_CORE:-}" = "1" ]; then
    APP_CSP="$(bash "$ROOT_DIR/deploy/app-csp.sh" "$STAGE")"
  fi
  echo "Building the security headers from the staged copy…"
  # RELAY_REPORT_URL идёт сюда наравне с RELAY_API_URL: политика обязана
  # разрешить тот хост, на который страница шлёт уведомление по ст.16, иначе
  # connect-src отклонит запрос молча и заявитель не увидит ничего.
  HEADERS_JSON="$(RELAY_API_URL="$RELAY_API_URL" \
    RELAY_REPORT_URL="${RELAY_REPORT_URL:-}" \
    RUN_NODE_MOUNT="$STAGE" bash "$ROOT_DIR/deploy/run-node.sh" \
    landing/security-headers.mjs "$STAGE")"

  export HEADERS_JSON APP_CSP
  # The key through the environment, not argv: an argument is visible in
  # ps to every local account for the life of the call. HEADERS_JSON
  # already travelled this way; the key beside it did not.
  BUNNY_API_KEY="$BUNNY_API_KEY" \
  python3 - "$BUNNY_PULL_ZONE_ID" <<'PYEOF'
import json, os, sys, urllib.error, urllib.request

zone = sys.argv[1]
key = os.environ.get("BUNNY_API_KEY", "")
data = json.loads(os.environ["HEADERS_JSON"])
headers = data["headers"]
print("  " + json.dumps(data["counted"]))

def action(header):
    return {
        "ActionType": 5,  # set response header — verified against the API, not remembered
        "ActionParameter1": header["name"],
        "ActionParameter2": header["value"],
        "ActionParameter3": None,
    }

# Under /app/ the app's own policy applies (the landing's script-src has no 'wasm-unsafe-eval' and its connect-src
# has only the relay). Bunny: PatternMatchingType 0 = MatchAny, 1 = MatchAll, 2 = MatchNone. APP_CSP is empty when
# the app is not in this deploy (prod): then the landing rule keeps matching "*" exactly as before.
APP_CSP = os.environ.get("APP_CSP", "")
landing_pattern, landing_type = ["*"], 0
if APP_CSP:
    landing_pattern, landing_type = ["*/app/*"], 2

# One rule, every header: an edge rule carries extra actions, so six rules per
# zone would be five more things to forget.
rule = {
    "Guid": None,
    **action(headers[0]),
    "ExtraActions": [action(h) for h in headers[1:]],
    "Enabled": True,
    "Description": "security headers (managed by deploy-landing.sh)",
    "TriggerMatchingType": 0,
    "Triggers": [{"Type": 0, "PatternMatches": landing_pattern, "PatternMatchingType": landing_type, "Parameter1": ""}],
}

rules = [rule]
if APP_CSP:
    # Same headers as the landing, except: the app CSP (+ frame-ancestors for Telegram) instead of the landing's;
    # no X-Frame-Options (DENY would contradict frame-ancestors); no Reporting-Endpoints (the app CSP has no report-to).
    app_headers = [{"name": "Content-Security-Policy", "value": APP_CSP}] + [
        h for h in headers
        if h["name"] not in ("Content-Security-Policy", "X-Frame-Options", "Reporting-Endpoints")]
    rules.append({
        "Guid": None,
        **action(app_headers[0]),
        "ExtraActions": [action(h) for h in app_headers[1:]],
        "Enabled": True,
        "Description": "app security headers (managed by deploy-landing.sh)",
        "TriggerMatchingType": 0,
        "Triggers": [{"Type": 0, "PatternMatches": ["*/app/*"], "PatternMatchingType": 0, "Parameter1": ""}],
    })

# Dry run: print the bodies, send nothing, no key needed.
if os.environ.get("EDGE_RULES_DRY_RUN") == "1":
    print(json.dumps(rules, indent=2))
    sys.exit(0)

# Replace our own rule rather than adding another: without the Guid every deploy
# would leave one more copy behind, and the last one to load would win silently.
def call(method, path, body=None):
    request = urllib.request.Request(
        f"https://api.bunny.net{path}", method=method,
        headers={"AccessKey": key, "content-type": "application/json"},
        data=json.dumps(body).encode() if body is not None else None)
    with urllib.request.urlopen(request, timeout=30) as response:
        raw = response.read()
        return json.loads(raw) if raw else {}

existing = call("GET", f"/pullzone/{zone}")
for item in rules:
    prefix = item["Description"].split(" (")[0]
    for found in existing.get("EdgeRules", []):
        # "app security headers" does not start with "security headers": the two rules never pick each other up.
        if (found.get("Description") or "").startswith(prefix):
            item["Guid"] = found["Guid"]
            break
    try:
        call("POST", f"/pullzone/{zone}/edgerules/addOrUpdate", item)
    except urllib.error.HTTPError as error:
        sys.exit(f"  edge rule refused: {error.code} {error.read()[:300]!r}")
    print(f"  {prefix} applied to zone {zone}"
          f" ({'updated' if item['Guid'] else 'created'}).")
PYEOF
else
  echo "BUNNY_PULL_ZONE_ID or BUNNY_API_KEY unset — security headers not applied." >&2
fi

if [ -n "${BUNNY_PULL_ZONE_ID:-}" ]; then
  echo "Purging pull zone ${BUNNY_PULL_ZONE_ID}…"
  curl -sS -X POST -H "AccessKey: ${PURGE_KEY}" \
    "https://api.bunny.net/pullzone/${BUNNY_PULL_ZONE_ID}/purgeCache" >/dev/null
  echo "  cache purged."
fi

echo "Landing deployed."
