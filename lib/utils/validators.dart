// lib/utils/validators.dart
// Fungsi validasi reusable untuk form Login dan Registrasi (P9).
// Aturan emas Flutter Form: kembalikan null jika isian valid, atau pesan error String jika tidak valid.

/// Pola dasar validasi format alamat email (tanpa spasi, memiliki '@' dan domain).
final RegExp _polaEmail = RegExp(
  r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
);

/// Memvalidasi email: wajib diisi, spasi awal/akhir diabaikan, dan format email valid.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return 'Email wajib diisi';
  }
  if (!_polaEmail.hasMatch(email)) {
    return 'Format email tidak valid';
  }
  return null;
}

/// Memvalidasi password: wajib diisi dan minimal 6 karakter.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) {
    return 'Password wajib diisi';
  }
  if (password.length < 6) {
    return 'Password minimal 6 karakter';
  }
  return null;
}

/// Memvalidasi nama lengkap: wajib diisi (spasi saja ditolak) dan minimal 3 karakter.
String? validateNama(String? value) {
  final nama = value?.trim() ?? '';
  if (nama.isEmpty) {
    return 'Nama wajib diisi';
  }
  if (nama.length < 3) {
    return 'Nama minimal 3 karakter';
  }
  return null;
}

/// Memvalidasi konfirmasi password agar sama persis dengan password utama.
String? validateKonfirmasiPassword(String? value, String password) {
  final konfirmasi = value ?? '';
  if (password.isEmpty && konfirmasi.isEmpty) {
    return 'Konfirmasi password wajib diisi';
  }
  if (konfirmasi != password) {
    return 'Konfirmasi password tidak sama';
  }
  return null;
}
