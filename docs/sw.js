const CACHE_NAME = 'lich2027-ltd-v1.0';
const CORE_ASSETS = [
  './',
  './index.html',
  './manifest.json',
  './assets/icon-180.png',
  './assets/icon-512.png',
  './assets/hp_nhahatlon.jpg',
  './assets/hp_hotambac.jpg',
  './assets/hp_lanha.jpg',
  './assets/hp_cauhoangvanthu.jpg',
  './assets/hp_caubinh.jpg',
  './assets/hp_hondau.jpg',
  './assets/tet2027_hoadao_goat.jpg',
  './assets/tet2027_hoamai_tet.jpg',
  './assets/tet2027_dongho_goat.jpg',
  './assets/tet2027_3dgold_goat.jpg'
];

self.addEventListener('install', (event) => {
  event.waitUntil(caches.open(CACHE_NAME).then((cache) => cache.addAll(CORE_ASSETS)));
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request).then((cached) => cached || fetch(event.request))
  );
});
