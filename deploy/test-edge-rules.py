#!/usr/bin/env python3
"""The edge rules built by deploy-landing.sh (dry run, nothing goes to Bunny) and landing/sw.js stay off /app/.

  python3 -I -B /abs/path/deploy/test-edge-rules.py
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(os.environ.get("EDGE_TEST_ROOT") or Path(__file__).resolve().parent.parent)
script = (ROOT / "deploy/deploy-landing.sh").read_text()
bodies = re.findall(r"<<'PYEOF'\n(.*?)\nPYEOF\n", script, re.S)
body = next(b for b in bodies if "edgerules/addOrUpdate" in b)

HEADERS = {"headers": [
    {"name": "Content-Security-Policy", "value": "default-src 'self'; script-src 'self'; connect-src 'self' https://n1-dev.relay.panov.id"},
    {"name": "Strict-Transport-Security", "value": "max-age=31536000"},
    {"name": "X-Frame-Options", "value": "DENY"},
], "counted": {}}
APP = ("default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; connect-src 'self' https://n1-dev.relay.panov.id "
       "wss://n1-dev.relay.panov.id; frame-ancestors https://web.telegram.org")


def run(app_csp):
    env = {"PATH": os.environ["PATH"], "EDGE_RULES_DRY_RUN": "1", "HEADERS_JSON": json.dumps(HEADERS), "APP_CSP": app_csp}
    out = subprocess.run([sys.executable, "-I", "-", "ZONE"], input=body, env=env, capture_output=True, text=True, check=True).stdout
    return json.loads(out[out.index("["):])


fails = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok:
        fails.append(what)


land, app = run(APP)
t = land["Triggers"][0]
check(t["PatternMatches"] == ["*/app/*"] and t["PatternMatchingType"] == 2,
      f"landing rule: {t['PatternMatches']} type {t['PatternMatchingType']} (want */app/* with 2)")
a = app["Triggers"][0]
check(a["PatternMatches"] == ["*/app/*"] and a["PatternMatchingType"] == 0,
      f"app rule: {a['PatternMatches']} type {a['PatternMatchingType']} (want */app/* with 0)")
vals = [app["ActionParameter2"]] + [x["ActionParameter2"] for x in app["ExtraActions"]]
check(any("'wasm-unsafe-eval'" in v and "https://n1-dev.relay.panov.id" in v for v in vals),
      "app rule carries 'wasm-unsafe-eval' and the relay in connect-src")
check(not any(x["ActionParameter1"] == "X-Frame-Options" for x in app["ExtraActions"]), "app rule has no X-Frame-Options")
check(not any("wasm-unsafe-eval" in x["ActionParameter2"] for x in [land] + land["ExtraActions"]),
      "landing rule has no 'wasm-unsafe-eval'")
check(land["Description"].startswith("security headers") and not app["Description"].startswith("security headers"),
      "descriptions do not collide")
(only,) = run("")
check(only["Triggers"][0]["PatternMatches"] == ["*"] and only["Triggers"][0]["PatternMatchingType"] == 0,
      "no app (prod): one landing rule, ['*'] type 0 as before")

sw = (ROOT / "landing/sw.js").read_text()
m = re.search(r"addEventListener\('fetch'.*?(if \(url\.origin === location\.origin && \(url\.pathname === '/app'[^\n]*return;)", sw, re.S)
check(bool(m) and sw.index(m.group(1)) < sw.index("respondWith"),
      "sw.js: early return for /app, /app/* before any respondWith")
print("FAILED" if fails else "PASSED")
sys.exit(1 if fails else 0)
