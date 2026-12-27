'use strict';

var CORE = [
  './',
  './index.html',
  './main.dart.js',
  './flutter_bootstrap.js',
  './flutter.js',
  './favicon.png',
  './manifest.json',
  './config.json',
  './canvaskit/chromium/canvaskit.js',
  './canvaskit/chromium/canvaskit.wasm',
  './canvaskit/canvaskit.js',
  './canvaskit/canvaskit.wasm'
];

function cacheNameFromBuild(build) {
  return 'devipro-' + (build || '1');
}

self.addEventListener('install', function (event) {
  event.waitUntil((async function () {
    var data = await fetch('./update.json?t=' + Date.now(), { cache: 'no-store' })
      .then(function (r) { return r.ok ? r.json() : {}; })
      .catch(function () { return {}; });
    var name = cacheNameFromBuild(data.build);
    var cache = await caches.open(name);
    await cache.addAll(CORE).catch(function () {});
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', function (event) {
  event.waitUntil((async function () {
    var data = await fetch('./update.json?t=' + Date.now(), { cache: 'no-store' })
      .then(function (r) { return r.ok ? r.json() : {}; })
      .catch(function () { return {}; });
    var keep = cacheNameFromBuild(data.build);
    var keys = await caches.keys();
    await Promise.all(keys.filter(function (k) {
      return k.indexOf('devipro-') === 0 && k !== keep;
    }).map(function (k) { return caches.delete(k); }));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', function (event) {
  var req = event.request;
  if (req.method !== 'GET') return;
  var url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname.indexOf('/api/') !== -1) return;
  if (/update\.json$/i.test(url.pathname)) return;

  event.respondWith((async function () {
    var cached = await caches.match(req);
    if (cached) return cached;
    var res = await fetch(req);
    if (res && res.ok) {
      var copy = res.clone();
      var keys = await caches.keys();
      var current = keys.filter(function (k) { return k.indexOf('devipro-') === 0; }).pop();
      if (current) {
        var cache = await caches.open(current);
        cache.put(req, copy);
      }
    }
    return res;
  })());
});
