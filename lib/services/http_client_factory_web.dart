// lib/services/http_client_factory_web.dart
import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

http.Client createPlatformHttpClient() => BrowserClient()..withCredentials = true;
