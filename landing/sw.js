// Service worker for the neighbro.place PWA shell. Versioned cache pattern
// adapted from noisen-app: precache the shell, stale-while-revalidate GETs.
// The deploy step replaces __BUILD__ with the git hash so a new deploy
// invalidates the old cache.
const CACHE = 'neighbro-__BUILD__';
// config.js is deliberately NOT precached: it carries the environment's
// Supabase target and can change without a new build hash, so it is served
// network-first (see the fetch handler) to avoid pinning a stale backend.
const PRECACHE = [
  '/',
  '/fonts.css',
  '/manifest.json',
  '/icons/icon.svg',
  '/icons/icon-192.png',
  '/icons/icon-512.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((c) => c.addAll(PRECACHE)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;

  // config.js: network-first so an environment/target change takes effect
  // without waiting for a new build hash; fall back to cache when offline.
  const url = new URL(event.request.url);
  // /app/* is the app core, a separate application with its own CSP and its own caching: this worker (scope "/")
  // must not answer for it, or it would serve the app from the landing's cache.
  if (url.origin === location.origin && (url.pathname === '/app' || url.pathname.startsWith('/app/'))) return;
  if (url.origin === location.origin && url.pathname === '/config.js') {
    event.respondWith(
      fetch(event.request).then((res) => {
        if (res.ok) {
          const clone = res.clone();
          caches.open(CACHE).then((c) => c.put(event.request, clone));
        }
        return res;
      }).catch(() => caches.match(event.request))
    );
    return;
  }

  event.respondWith(
    caches.match(event.request).then((cached) => {
      const net = fetch(event.request).then((res) => {
        if (res.ok && new URL(event.request.url).origin === location.origin) {
          const clone = res.clone();
          caches.open(CACHE).then((c) => c.put(event.request, clone));
        }
        return res;
      }).catch(() => {
        // Offline and uncached: for a page navigation, fall back to a cached shell so we
        // never show the browser error page. Each language is its own page under /xx/, so
        // prefer that language's shell and only then the root, which is English.
        if (event.request.mode === 'navigate') {
          const segment = url.pathname.split('/')[1];
          const shell = /^[a-z]{2}$/.test(segment) ? `/${segment}/` : '/';
          return caches.match(shell).then((page) => page || caches.match('/'));
        }
        return cached;
      });
      return cached || net;
    })
  );
});
