'use strict';

// Keeps the whole app on the device, so Moji opens and works with no connection.
// The build (tool/make_sw.py) writes the version and the list of files below. Run from source
// they stay empty, and the worker then only keeps what is visited.
const VERSION = '__VERSION__';
const FILES = /*FILES*/[]/*END*/;
// The drawing engine comes in a few builds. Chrome and Edge use one, other browsers another, so
// only the matching one is kept up front (the other is still kept if it is ever used).
const CHROMIUM_ONLY = /*CHROMIUM*/[]/*END*/;
const OTHER_ONLY = /*OTHER*/[]/*END*/;
const CACHE = 'moji-' + VERSION;
const IS_CHROMIUM = /(Chrome|Chromium|Edg|OPR)\//.test(self.navigator.userAgent);

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    const files = FILES.concat(IS_CHROMIUM ? CHROMIUM_ONLY : OTHER_ONLY);
    // A few at a time. A file already kept (by an earlier, interrupted install) is not fetched again,
    // and a failed one is tried a few times.
    let next = 0;
    const failed = [];
    const worker = async () => {
      while (next < files.length) {
        const file = files[next++];
        if (await cache.match(file)) continue;
        let done = false;
        for (let attempt = 0; attempt < 4 && !done; attempt++) {
          try {
            await cache.add(new Request(file, { cache: 'reload' }));
            done = true;
          } catch (_) {
            await new Promise((resolve) => setTimeout(resolve, 300 * (attempt + 1)));
          }
        }
        if (!done) failed.push(file);
      }
    };
    await Promise.all(Array.from({ length: 12 }, worker));
    // Do not switch to a copy with holes in it: the browser tries this install again on the next visit,
    // and carries on from what is already kept. Until then the app simply runs from the network.
    if (failed.length) throw new Error('Could not keep ' + failed.length + ' files, e.g. ' + failed[0]);
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith('moji-') && name !== CACHE) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  // Only the app's own files. The friends server and anything else go straight to the network.
  if (url.origin !== self.location.origin) return;
  event.respondWith(answer(request));
});

async function answer(request) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(request, { ignoreSearch: true });
  if (hit) return hit;
  if (request.mode === 'navigate') {
    const page = await cache.match('index.html');
    if (page) return page;
  }
  const response = await fetch(request);
  if (response.ok && response.type === 'basic') cache.put(request, response.clone());
  return response;
}
