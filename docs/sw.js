// Newest version first when online; the saved copy when offline or very slow.
const CACHE = 'scheurkalender-v2';
const FILES = [
  './', 'style.css', 'app.js', 'calendar.js', 'manifest.webmanifest',
  'data/birthdays.json', 'data/artists.json', 'data/top40hits.json',
  'icons/icon-180.png', 'icons/icon-192.png', 'icons/icon-512.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(caches.open(CACHE)
    .then((cache) => cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' }))))
    .then(() => self.skipWaiting()));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(caches.keys()
    .then((keys) => Promise.all(keys
      .filter((key) => key.startsWith('scheurkalender-') && key !== CACHE)
      .map((key) => caches.delete(key))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope)) return;

  const saved = caches.match(request, { ignoreSearch: true });
  const fresh = fetch(request, { cache: 'no-cache' }).then(async (response) => {
    if (response.ok) {
      const copy = response.clone();
      await (await caches.open(CACHE)).put(request, copy);
    }
    return response;
  });
  event.waitUntil(fresh.catch(() => {}));
  event.respondWith((async () => {
    const slow = new Promise((resolve) => setTimeout(resolve, 3000));
    const response = await Promise.race([fresh.catch(() => undefined), slow]);
    return response || (await saved) || fresh;
  })());
});
