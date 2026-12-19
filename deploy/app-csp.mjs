// Prints the app's Content-Security-Policy header value, built by the core's own cspPage() (xor.ad app/src/csp.ts),
// so the policy is not copied into this repo.
//
//   node deploy/app-csp.mjs <path-to-csp.ts>      env: RELAY_API_URL
//
// Same string as CSP_HEADER in the core's app/vite.config.ts: cspPage(VITE_NODE_URL) + frame-ancestors for Telegram.
// Importing a .ts file needs Node's type stripping (default from Node 22.18 / 23.6).
import { pathToFileURL } from "node:url";

const file = process.argv[2];
if (!file) {
  console.error("usage: app-csp.mjs <csp.ts>");
  process.exit(2);
}
const { cspPage } = await import(pathToFileURL(file).href);
const node = (process.env.RELAY_API_URL || "").replace(/\/$/, "");
process.stdout.write(`${cspPage(node)}; frame-ancestors https://web.telegram.org`);
