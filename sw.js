// Service worker: aplicația pornește și fără internet.
// Când modifici index.html, crește VERSION ca telefonul să ia versiunea nouă.
const VERSION = 'bsv-v1.2.0';
const SHELL = ['./', './index.html', './manifest.webmanifest', './icons/logo.svg', './icons/icon-180.png', './icons/icon-192.png', './icons/icon-512.png'];
const CDN = ['https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js',
             'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/dist/umd/supabase.js'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(VERSION).then(c => c.addAll(SHELL).then(() => Promise.allSettled(CDN.map(u => c.add(u))))));
  self.skipWaiting();
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== 'GET') return;
  // Supabase și cursul valutar: mereu din rețea, fără cache
  if (url.hostname.endsWith('supabase.co') || url.hostname.includes('frankfurter')) return;
  if (url.origin === location.origin) {
    // pagina proprie: întâi rețeaua (ca să vezi imediat modificările), cache doar offline
    e.respondWith(fetch(req).then(r => { const copy = r.clone(); caches.open(VERSION).then(c => c.put(req, copy)); return r; })
      .catch(() => caches.match(req).then(r => r || caches.match('./index.html'))));
  } else {
    // biblioteci CDN: întâi cache-ul
    e.respondWith(caches.match(req).then(r => r || fetch(req).then(res => { const copy = res.clone(); caches.open(VERSION).then(c => c.put(req, copy)); return res; })));
  }
});
