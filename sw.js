/* SmartTontine : cache hors ligne. Changer V à chaque mise à jour pour renouveler le cache. */
const V = "smarttontine-v3";
const CORE = ["./", "./index.html", "./manifest.webmanifest", "./icon-192.png", "./icon-512.png", "./apple-touch-icon.png"];
const OPTIONAL = ["./icon-maskable-192.png", "./icon-maskable-512.png", "./Manrope.woff2"];

self.addEventListener("install", e => {
  e.waitUntil((async () => {
    const c = await caches.open(V);
    await c.addAll(CORE);
    /* Fichiers facultatifs : leur absence ne doit jamais bloquer l'installation */
    await Promise.all(OPTIONAL.map(u => c.add(u).catch(() => {})));
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", e => {
  e.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k !== V).map(k => caches.delete(k)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", e => {
  const q = e.request;
  if (q.method !== "GET" || new URL(q.url).origin !== location.origin) return;
  e.respondWith((async () => {
    try {
      const r = await fetch(q);
      /* On ne garde en cache que les réponses valides (pas les erreurs 404) */
      if (r.ok) { const cp = r.clone(); caches.open(V).then(c => c.put(q, cp)); }
      return r;
    } catch (err) {
      const hit = await caches.match(q, { ignoreSearch: true });
      if (hit) return hit;
      if (q.mode === "navigate") return (await caches.match("./index.html")) || Response.error();
      return Response.error();
    }
  })());
});
