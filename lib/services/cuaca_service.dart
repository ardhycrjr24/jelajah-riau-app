// lib/services/cuaca_service.dart
// Layanan pemanggilan OpenWeather Current Weather API menggunakan package http (P12).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/cuaca.dart';

/// API key OpenWeather yang disuntikkan saat build/run via `--dart-define-from-file=env.json`.
const String _defaultOwmApiKey = String.fromEnvironment('OWM_API_KEY');

/// Layanan pengambil data cuaca terkini dari OpenWeather.
///
/// Membedakan kepemilikan `http.Client`: client yang dibuat internal selalu
/// ditutup pada blok `finally`, sedangkan client yang diinjeksi dari luar
/// (misalnya `MockClient` pada pengujian) tidak ditutup oleh service ini.
class CuacaService {
  static const Duration defaultTimeout = Duration(seconds: 10);

  final http.Client? _injectedClient;

  /// API key opsional untuk pengujian; `null` berarti memakai `OWM_API_KEY` dari dart-define.
  final String? apiKey;

  /// Batas waktu permintaan HTTP (bawaan 10 detik).
  final Duration timeout;

  const CuacaService({
    http.Client? client,
    this.apiKey,
    this.timeout = defaultTimeout,
  }) : _injectedClient = client;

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
  /// Pesan kesalahan sengaja disusun tanpa menyertakan URL mentah maupun API key.
  Future<Cuaca> ambilCuaca(double lat, double lon) async {
    final key = (apiKey ?? _defaultOwmApiKey).trim();
    if (key.isEmpty) {
      throw Exception('API key belum diatur');
    }

    final uri = buildWeatherUri(lat: lat, lon: lon, apiKey: key);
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
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server cuaca. Periksa koneksi internet Anda.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal terhubung ke server cuaca. Periksa koneksi internet Anda.',
      );
    } on FormatException {
      throw Exception('Format respons cuaca tidak valid.');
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
