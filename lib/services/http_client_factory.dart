// lib/services/http_client_factory.dart
// Factory HTTP client lintas platform:
// - Flutter Web: BrowserClient dengan `withCredentials = true` agar HttpOnly session cookie
//   Better Auth terkirim lintas subdomain (`jelajahriau.web.id` <-> `api.jelajahriau.web.id`).
// - Android/IO: http.Client standar (autentikasi memakai Authorization: Bearer <signed-token>).

import 'package:http/http.dart' as http;

import 'http_client_factory_io.dart'
    if (dart.library.js_interop) 'http_client_factory_web.dart' as impl;

http.Client createPlatformHttpClient() => impl.createPlatformHttpClient();
