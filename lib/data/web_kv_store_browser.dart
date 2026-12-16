// lib/data/web_kv_store_browser.dart
// Implementasi aman `window.localStorage` untuk Flutter Web memakai `dart:js_interop`
// tanpa package eksternal tambahan.

import 'dart:js_interop';

@JS('window.localStorage')
external _JsStorage? get _localStorage;

extension type _JsStorage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

final Map<String, String> _fallback = <String, String>{};

String? readBrowserStorage(String key) {
  try {
    final storage = _localStorage;
    if (storage != null) {
      return storage.getItem(key.toJS)?.toDart;
    }
  } catch (_) {
    // Fallback aman bila mode privat browser membatasi akses localStorage.
  }
  return _fallback[key];
}

void writeBrowserStorage(String key, String value) {
  _fallback[key] = value;
  try {
    _localStorage?.setItem(key.toJS, value.toJS);
  } catch (_) {
    // Tetap simpan di memori sesi bila quota/izin localStorage ditolak.
  }
}

void removeBrowserStorage(String key) {
  _fallback.remove(key);
  try {
    _localStorage?.removeItem(key.toJS);
  } catch (_) {
    // Abaikan jika localStorage tidak tersedia.
  }
}
