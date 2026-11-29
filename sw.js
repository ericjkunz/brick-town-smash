// Brick Town Smash offline support.
// The game page is fetched fresh whenever there is a connection (so updates show up straight away)
// and falls back to the saved copy when offline. three.js and the font are kept after the first visit.
// Bump VERSION if you add or rename files in CORE or CDN.
const VERSION = 'bts-v1';
const CORE = ['./', './index.html', './manifest.webmanifest', './icon-180.png', './icon-192.png', './icon-512.png'];
const CDN = [
  'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js',
  'https://fonts.googleapis.com/css2?family=Fredoka:wght@500;700&display=swap'
];
const CDN_HOSTS = ['cdnjs.cloudflare.com', 'fonts.googleapis.com', 'fonts.gstatic.com'];

self.addEventListener('install', e => {
  e.waitUntil((async () => {
    const c = await caches.open(VERSION);
    await c.addAll(CORE);
    for (const u of CDN) {
      try {
        const r = await fetch(u, { mode: 'cors' });
        if (!r.ok) continue;
        await c.put(u, r.clone());
        if (u.includes('fonts.googleapis')) {
          const css = await r.text();
          for (const m of css.matchAll(/url\((https:[^)]+)\)/g)) {
            try { const f = await fetch(m[1], { mode: 'cors' }); if (f.ok) await c.put(m[1], f); } catch (_) {}
          }
        }
      } catch (_) {}
    }
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', e => {
  e.waitUntil((async () => {
    for (const k of await caches.keys()) if (k !== VERSION) await caches.delete(k);
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (req.mode === 'navigate') { e.respondWith(pageFirst(req)); return; }
  if (url.origin === location.origin || CDN_HOSTS.includes(url.hostname)) e.respondWith(savedFirst(req));
});

async function pageFirst(req) {
  const c = await caches.open(VERSION);
  try {
    const r = await Promise.race([
      fetch(req.url, { cache: 'no-store' }),
      new Promise((_, no) => setTimeout(() => no(new Error('slow')), 4000))
    ]);
    if (r && r.ok && !r.redirected) { c.put('./index.html', r.clone()); return r; }
    if (r && r.ok) return r;
    throw new Error('bad');
  } catch (_) {
    return (await c.match('./index.html')) || (await c.match('./')) || Response.error();
  }
}

async function savedFirst(req) {
  const c = await caches.open(VERSION);
  const hit = await c.match(req, { ignoreVary: true, ignoreSearch: new URL(req.url).origin === location.origin });
  if (hit) return hit;
  try {
    const r = await fetch(req);
    if (r.ok || r.type === 'opaque') c.put(req, r.clone());
    return r;
  } catch (_) {
    return Response.error();
  }
}
