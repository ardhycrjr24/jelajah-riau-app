// lib/services/cuaca_service.dart
// Layanan pemanggilan OpenWeather Current Weather API menggunakan package http (P12).

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cuaca.dart';
import '../utils/network_error_helper.dart';

/// API key OpenWeather yang disuntikkan saat build/run lokal Android via `--dart-define-from-file=env.json`.
/// Jangan pernah menyuntikkan nilai ini pada bundle produksi Flutter Web.
const String _defaultOwmApiKey = String.fromEnvironment('OWM_API_KEY');

/// Base URL backend proxy (mis. `https://api.jelajahriau.web.id`) agar Flutter Web
/// dan build produksi mengambil cuaca melalui Worker proxy tanpa API key di klien.
const String _defaultApiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Layanan pengambil data cuaca terkini dari OpenWeather atau backend proxy.
///
/// Membedakan kepemilikan `http.Client`: client yang dibuat internal selalu
/// ditutup pada blok `finally`, sedangkan client yang diinjeksi dari luar
/// (misalnya `MockClient` pada pengujian) tidak ditutup oleh service ini.
class CuacaService {
  static const Duration defaultTimeout = Duration(seconds: 10);

  final http.Client? _injectedClient;

  /// API key opsional untuk pengujian; `null` berarti memakai `OWM_API_KEY` dari dart-define.
  final String? apiKey;

  /// Base URL backend proxy opsional (mis. `https://api.jelajahriau.web.id`).
  final String? apiBaseUrl;

  /// Batas waktu permintaan HTTP (bawaan 10 detik).
  final Duration timeout;

  const CuacaService({
    http.Client? client,
    this.apiKey,
    this.apiBaseUrl,
    this.timeout = defaultTimeout,
  }) : _injectedClient = client;

  /// Menyusun URI proxy backend Cloudflare Worker (`/api/weather?lat=...&lon=...`)
  /// sehingga API key OpenWeather tetap aman di Cloudflare Secrets.
  static Uri buildProxyWeatherUri({
    required String baseUrl,
    required double lat,
    required double lon,
  }) {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalized/api/weather').replace(
      queryParameters: <String, String>{
        'lat': lat.toString(),
        'lon': lon.toString(),
      },
    );
  }

  /// Menyusun URI endpoint OpenWeather Current Weather dengan `units=metric` dan `lang=id`.
  static Uri buildWeatherUri({
    required double lat,
    required double lon,
    required String apiKey,
  }) {
    return Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'units': 'metric',
      'lang': 'id',
      'appid': apiKey,
    });
  }

  /// Mengambil data cuaca terkini berdasarkan koordinat [lat] dan [lon].
  ///
  /// Jika [apiBaseUrl] (atau `--dart-define=API_BASE_URL`) disetel dan [apiKey]
  /// tidak secara eksplisit diinjeksi, layanan memanggil proxy backend aman.
  /// Pesan kesalahan sengaja disusun tanpa menyertakan URL mentah maupun API key.
  Future<Cuaca> ambilCuaca(double lat, double lon) async {
    final proxyBase = (apiBaseUrl ?? _defaultApiBaseUrl).trim();
    final key = (apiKey ?? _defaultOwmApiKey).trim();
    final useProxy = proxyBase.isNotEmpty && apiKey == null;

    if (!useProxy && key.isEmpty) {
      throw Exception('API key belum diatur');
    }

    final uri = useProxy
        ? buildProxyWeatherUri(baseUrl: proxyBase, lat: lat, lon: lon)
        : buildWeatherUri(lat: lat, lon: lon, apiKey: key);
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? http.Client();

    try {
      final response = await client.get(uri).timeout(timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Format respons cuaca tidak valid');
        }
        return Cuaca.fromJson(decoded);
      }

      if (response.statusCode == 401) {
        throw Exception('API key salah atau belum aktif');
      }
      if (response.statusCode == 404) {
        throw Exception('Data cuaca untuk lokasi ini tidak ditemukan');
      }
      if (response.statusCode == 429) {
        throw Exception(
          'Batas permintaan API tercapai. Coba beberapa saat lagi.',
        );
      }

      throw Exception('Gagal memuat cuaca (kode ${response.statusCode})');
    } on TimeoutException {
      throw Exception(
        'Permintaan cuaca melebihi batas waktu. Periksa koneksi internet Anda.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal terhubung ke server cuaca. Periksa koneksi internet Anda.',
      );
    } on FormatException {
      throw Exception('Format respons cuaca tidak valid.');
    } catch (error) {
      if (isNetworkSocketException(error)) {
        throw Exception(
          'Tidak dapat terhubung ke server cuaca. Periksa koneksi internet Anda.',
        );
      }
      rethrow;
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }
}

/// Fungsi ringkas sesuai Jobsheet P12 untuk mengambil cuaca terkini dari koordinat.
Future<Cuaca> ambilCuaca(double lat, double lon) {
  return const CuacaService().ambilCuaca(lat, lon);
}
