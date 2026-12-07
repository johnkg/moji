{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings on purpose. Flutter's own service worker is deprecated and only removes
// itself. Moji registers its own (sw.js, from index.html).
_flutter.loader.load();
