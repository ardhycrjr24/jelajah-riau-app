// lib/data/web_kv_store_stub.dart
final Map<String, String> _memoryFallback = <String, String>{};

String? readBrowserStorage(String key) => _memoryFallback[key];
void writeBrowserStorage(String key, String value) {
  _memoryFallback[key] = value;
}

void removeBrowserStorage(String key) {
  _memoryFallback.remove(key);
}
