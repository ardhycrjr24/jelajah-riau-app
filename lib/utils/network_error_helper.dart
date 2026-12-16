// lib/utils/network_error_helper.dart
// Deteksi aman kesalahan soket lintas platform tanpa mengimpor `dart:io` pada Flutter Web.

import 'network_error_web.dart'
    if (dart.library.io) 'network_error_io.dart' as impl;

/// Mengembalikan `true` jika [error] adalah `SocketException` pada platform IO/native.
bool isNetworkSocketException(Object error) => impl.isNetworkSocketException(error);
