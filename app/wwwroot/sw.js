// Keeps the screens of ServiceRail on the device, so that the app opens without a connection. It never keeps an answer of the server:
// customer data is only in the locked store of the app.
const V = 'sr-5bf770da1c6b1119'
const FILES = ["/","/assets/index-B3e9AxlI.js","/assets/index-joaypJtB.css","/icon.svg","/icon-192.png","/icon-512.png","/manifest.webmanifest"]

addEventListener('install', e =>
  e.waitUntil(
    caches
      .open(V)
      .then(c => c.addAll(FILES.map(f => new Request(f, { cache: 'reload' }))))
      .then(() => skipWaiting()),
  ),
)
addEventListener('activate', e =>
  e.waitUntil(
    caches
      .keys()
      .then(l => Promise.all(l.filter(k => k.startsWith('sr-') && k !== V).map(k => caches.delete(k))))
      .then(() => clients.claim()),
  ),
)
addEventListener('fetch', e => {
  const u = new URL(e.request.url)
  if (e.request.method !== 'GET' || u.origin !== location.origin || /^\/(api|files|pdf|print)(\/|$|\.)/.test(u.pathname)) return
  if (e.request.mode === 'navigate') {
    // The server first, so that a new version is used at once. The kept copy when there is no answer.
    const kept = () => caches.open(V).then(c => c.match('/'))
    e.respondWith(
      Promise.race([fetch(e.request), new Promise((_, no) => setTimeout(no, 5000))]).then(
        async r => (r.status >= 500 ? ((await kept()) ?? r) : r),
        async () => (await kept()) ?? fetch(e.request),
      ),
    )
  } else if (FILES.includes(u.pathname)) e.respondWith(caches.open(V).then(async c => (await c.match(u.pathname)) ?? fetch(e.request)))
})
