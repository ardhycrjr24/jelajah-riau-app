// lib/screens/register_screen.dart
// Layar registrasi akun baru (simulasi tanpa menyimpan data ke database, tahap P9).

import 'package:flutter/material.dart';

import '../utils/validators.dart';

/// Layar pendaftaran akun simulasi dengan validasi nama, email, password,
/// dan konfirmasi password menggunakan validator di `lib/utils/validators.dart`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _konfirmasiController = TextEditingController();

  bool _sembunyikanPassword = true;
  bool _sembunyikanKonfirmasi = true;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  /// Memvalidasi form registrasi; jika lolos tampilkan SnackBar simulasi dan kembali ke Login.
  void _handleDaftar() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          content: const Text('Registrasi berhasil (simulasi)'),
        ),
      );
    Navigator.pop(context);
  }

  InputDecoration _buildInputDecoration({
    required BuildContext context,
    required String hintText,
    required IconData prefixIcon,
    String? helperText,
    Widget? suffixIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      helperStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(
        color: colorScheme.outline,
      ),
      filled: true,
      fillColor: colorScheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      prefixIcon: Icon(prefixIcon, size: 20, color: colorScheme.onSurfaceVariant),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Daftar Akun',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Buat akun untuk mulai menjelajahi daftar 12 kabupaten dan kota di Provinsi Riau.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),

              // Kartu form registrasi Material 3
              Card(
                margin: EdgeInsets.zero,
                elevation: 0.5,
                color: colorScheme.surfaceContainerLowest,
                shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Kolom Nama Lengkap
                        Text(
                          'Nama Lengkap',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('register_nama_field'),
                          controller: _namaController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: validateNama,
                          decoration: _buildInputDecoration(
                            context: context,
                            hintText: 'Masukkan nama lengkap',
                            prefixIcon: Icons.person_outline,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Kolom Email
                        Text(
                          'Email',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('register_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: validateEmail,
                          decoration: _buildInputDecoration(
                            context: context,
                            hintText: 'nama@email.com',
                            prefixIcon: Icons.mail_outline,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Kolom Password dengan ikon mata
                        Text(
                          'Password',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('register_password_field'),
                          controller: _passwordController,
                          obscureText: _sembunyikanPassword,
                          textInputAction: TextInputAction.next,
                          validator: validatePassword,
                          decoration: _buildInputDecoration(
                            context: context,
                            hintText: 'Minimal 6 karakter',
                            helperText: 'Minimal 6 karakter',
                            prefixIcon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              key: const Key('register_password_eye_btn'),
                              tooltip: _sembunyikanPassword
                                  ? 'Tampilkan password'
                                  : 'Sembunyikan password',
                              icon: Icon(
                                _sembunyikanPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () {
                                setState(() {
                                  _sembunyikanPassword = !_sembunyikanPassword;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Kolom Konfirmasi Password dengan ikon mata
                        Text(
                          'Konfirmasi Password',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('register_konfirmasi_field'),
                          controller: _konfirmasiController,
                          obscureText: _sembunyikanKonfirmasi,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleDaftar(),
                          validator: (value) => validateKonfirmasiPassword(
                            value,
                            _passwordController.text,
                          ),
                          decoration: _buildInputDecoration(
                            context: context,
                            hintText: 'Ulangi password',
                            prefixIcon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              key: const Key('register_konfirmasi_eye_btn'),
                              tooltip: _sembunyikanKonfirmasi
                                  ? 'Tampilkan konfirmasi password'
                                  : 'Sembunyikan konfirmasi password',
                              icon: Icon(
                                _sembunyikanKonfirmasi
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () {
                                setState(() {
                                  _sembunyikanKonfirmasi =
                                      !_sembunyikanKonfirmasi;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Tombol Daftar penuh berbentuk pil
                        SizedBox(
                          height: 50,
                          child: FilledButton(
                            key: const Key('register_submit_btn'),
                            onPressed: _handleDaftar,
                            style: FilledButton.styleFrom(
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Daftar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Tautan kembali ke layar Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Sudah punya akun?',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    key: const Key('register_to_login_btn'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Masuk',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
