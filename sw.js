// Build replaces this revision with a hash of the app and public configuration.
const REVISION = 'source-v21';
const SCOPE = new URL(self.registration.scope);
const CACHE_PREFIX = 'wdc-field:' + SCOPE.href + ':';
const CACHE_NAME = CACHE_PREFIX + REVISION;
const SHELL = ['index.html', 'config.js', 'runtime-config.js', 'manifest.json', 'WDC_fieldApp.png'];
const CDN = new Set(['cdn.jsdelivr.net', 'fonts.googleapis.com', 'fonts.gstatic.com']);

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache =>
    cache.addAll(SHELL.map(asset => new URL(asset, SCOPE).href))
  ).then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(
    keys.filter(key => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
      .map(key => caches.delete(key))
  )).then(() => self.clients.claim()));
});

self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  const local = url.origin === SCOPE.origin && url.pathname.startsWith(SCOPE.pathname);
  // Production can control a first visit to /staging/. Let that page install
  // its own worker without caching staging files in the production cache.
  if (local && url.pathname.startsWith(SCOPE.pathname + 'staging/')) return;
  // Database, Auth and signed photo requests go straight to the network.
  if (!local && !CDN.has(url.hostname)) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);
    if (!local) {
      const cached = await cache.match(event.request);
      if (cached) return cached;
    }
    try {
      const response = await fetch(event.request);
      if (response.ok) await cache.put(event.request, response.clone());
      return response;
    } catch (error) {
      const cached = await cache.match(event.request);
      if (cached) return cached;
      if (local && event.request.mode === 'navigate') {
        const shell = await cache.match(new URL('index.html', SCOPE).href);
        if (shell) return shell;
      }
      throw error;
    }
  })());
});
