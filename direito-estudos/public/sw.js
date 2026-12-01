const VERSION = 'juris-v1';
const PAGES = VERSION + '-paginas';
const ASSETS = VERSION + '-arquivos';
const PRECACHE = ['/manifest.webmanifest', '/icon.svg', '/icon-192.png', '/icon-512.png'];

const OFFLINE_HTML = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Sem conexão · Juris Estudos</title>
<style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#f7f5f0;color:#0f1e38;font-family:system-ui,sans-serif;text-align:center;padding:24px}
.c{max-width:380px}h1{font-family:Georgia,serif;font-size:24px;margin:0 0 8px}p{color:#475569;line-height:1.5}
a{display:inline-block;margin-top:16px;padding:10px 18px;border-radius:10px;background:#0f1e38;color:#fff;text-decoration:none}</style></head>
<body><div class="c"><h1>Sem conexão</h1><p>Esta página ainda não foi aberta com internet neste aparelho, então ela está disponível quando a conexão voltar.</p><p>As páginas que você já abriu continuam disponíveis offline.</p><a href="/dashboard">Ir para Assuntos</a></div></body></html>`;

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(ASSETS)
      .then(cache => Promise.all(PRECACHE.map(u => cache.add(u).catch(() => null))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => !k.startsWith(VERSION)).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('message', event => {
  if (event.data && event.data.type === 'LIMPAR') {
    event.waitUntil(caches.delete(PAGES));
  }
});

const isStatic = url =>
  url.pathname.startsWith('/_next/static/') ||
  /\.(?:png|svg|ico|webmanifest|woff2?|css|js)$/.test(url.pathname);

self.addEventListener('fetch', event => {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname === '/sw.js') return;

  if (req.mode === 'navigate') {
    event.respondWith(paginaRedePrimeiro(req, url));
    return;
  }
  if (isStatic(url)) {
    event.respondWith(arquivoCachePrimeiro(req));
  }
});

async function paginaRedePrimeiro(req, url) {
  const cache = await caches.open(PAGES);
  const key = url.origin + url.pathname + url.search;
  try {
    const res = await fetch(req);
    if (res.ok && !res.redirected && res.type === 'basic' && !url.pathname.startsWith('/login')) {
      cache.put(key, res.clone());
    }
    return res;
  } catch (e) {
    const hit = (await cache.match(key)) || (await cache.match(url.origin + url.pathname));
    if (hit) return hit;
    return new Response(OFFLINE_HTML, { status: 503, headers: { 'Content-Type': 'text/html; charset=utf-8' } });
  }
}

async function arquivoCachePrimeiro(req) {
  const cache = await caches.open(ASSETS);
  const hit = await cache.match(req);
  if (hit) return hit;
  try {
    const res = await fetch(req);
    if (res.ok) cache.put(req, res.clone());
    return res;
  } catch (e) {
    return new Response('', { status: 504 });
  }
}
