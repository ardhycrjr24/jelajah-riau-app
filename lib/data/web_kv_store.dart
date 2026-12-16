// lib/data/web_kv_store.dart
// Penyimpanan key-value lokal browser (`window.localStorage`) lintas platform
// dengan fallback in-memory pada non-Web atau saat storage browser dibatasi.

import 'web_kv_store_stub.dart'
    if (dart.library.js_interop) 'web_kv_store_browser.dart' as impl;

String? readBrowserStorage(String key) => impl.readBrowserStorage(key);
void writeBrowserStorage(String key, String value) =>
    impl.writeBrowserStorage(key, value);
void removeBrowserStorage(String key) => impl.removeBrowserStorage(key);
