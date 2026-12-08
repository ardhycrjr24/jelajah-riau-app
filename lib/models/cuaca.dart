// lib/models/cuaca.dart
// Model data cuaca terkini dari OpenWeather Current Weather API (P12).

/// Data cuaca ringkas untuk satu kabupaten/kota berdasarkan koordinat `lat`/`lon`.
class Cuaca {
  final double suhu;
  final String deskripsi;
  final String ikon;
  final int kelembapan;
  final double kecepatanAngin;

  const Cuaca({
    required this.suhu,
    required this.deskripsi,
    required this.ikon,
    required this.kelembapan,
    required this.kecepatanAngin,
  });

  /// URL gambar ikon cuaca resmi OpenWeather.
  String get iconUrl => 'https://openweathermap.org/img/wn/$ikon@2x.png';

  /// Memetakan respons JSON OpenWeather (`/data/2.5/weather`) ke objek [Cuaca].
  factory Cuaca.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'];
    final mainMap = json['main'];
    final windMap = json['wind'];

    if (weatherList is! List || weatherList.isEmpty) {
      throw const FormatException('Format data cuaca tidak valid');
    }
    final firstWeather = weatherList.first;
    if (firstWeather is! Map<String, dynamic> ||
        mainMap is! Map<String, dynamic> ||
        windMap is! Map<String, dynamic>) {
      throw const FormatException('Format data cuaca tidak valid');
    }

    final temp = mainMap['temp'];
    final humidity = mainMap['humidity'];
    final speed = windMap['speed'];
    final description = firstWeather['description'];
    final icon = firstWeather['icon'];

    if (temp is! num ||
        humidity is! num ||
        speed is! num ||
        description is! String ||
        icon is! String) {
      throw const FormatException('Format data cuaca tidak valid');
    }

    return Cuaca(
      suhu: temp.toDouble(),
      deskripsi: description,
      ikon: icon,
      kelembapan: humidity.toInt(),
      kecepatanAngin: speed.toDouble(),
    );
  }
}
