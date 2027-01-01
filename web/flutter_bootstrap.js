{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings on purpose. Flutter's own service worker is deprecated and only removes
// itself. Moji registers its own (sw.js, from index.html).
// Resolve against the app base (including the Pages subpath) so a cold start
// uses the CanvasKit files already cached by sw.js, even without HTTP cache.
_flutter.loader.load({
  config: { canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href },
});
