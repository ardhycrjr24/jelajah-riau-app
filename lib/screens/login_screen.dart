// lib/screens/login_screen.dart
// Layar autentikasi dummy (P9/P10) dengan validasi form dan simulasi loading 1 detik.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/jelajah_crest.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// Layar masuk Jelajah Riau menggunakan akun dummy:
/// `admin@jelajahriau.id` / `riau123`.
/// Jika login valid, halaman diganti (`pushReplacement`) ke `HomeScreen(email: email)`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _dummyEmail = 'admin@jelajahriau.id';
  static const String _dummyPassword = 'riau123';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _sembunyikanPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Memvalidasi isian, mensimulasikan proses 1 detik, lalu mengecek akun dummy.
  Future<void> _handleLogin() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    if (email == _dummyEmail && password == _dummyPassword) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => HomeScreen(email: email)),
      );
      return;
    }

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          content: const Text('Email atau password salah'),
        ),
      );
  }

  /// Membuka layar registrasi akun baru sambil menutup SnackBar lama jika masih tampil.
  void _bukaRegistrasi() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  InputDecoration _buildInputDecoration({
    required BuildContext context,
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InputDecoration(
      hintText: hintText,
      hintStyle: textTheme.bodyLarge?.copyWith(color: colorScheme.outline),
      filled: true,
      fillColor: _isLoading
          ? colorScheme.surfaceContainerLow
          : colorScheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      prefixIcon: Icon(
        prefixIcon,
        size: 20,
        color: _isLoading ? colorScheme.outline : colorScheme.onSurfaceVariant,
      ),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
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

    final screenSize = MediaQuery.sizeOf(context);

    // Logo mengikuti lebar dan tinggi layar agar tetap proporsional pada
    // Android kecil maupun besar. Layar pendek memakai komposisi lebih ringkas
    // supaya tautan Daftar tetap terlihat tanpa mengubah desain kartu form.
    final compact = screenSize.height < 700;
    final crestSize = math
        .min(screenSize.width * 0.27, screenSize.height * 0.14)
        .clamp(84.0, 112.0)
        .toDouble();
    final titleSize = compact ? 32.0 : 34.0;

    return Scaffold(
      backgroundColor: ConceptBColors.ivoryBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: compact ? 16 : 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header identitas aplikasi memakai logo kapal layar yang sama
                // dengan Splash Screen V2.1, tanpa kotak atau ikon generik.
                Column(
                  children: [
                    JelajahCrest(
                      key: const Key('login_crest'),
                      size: crestSize,
                    ),
                    SizedBox(height: compact ? 4 : 8),
                    Text(
                      'Jelajah Riau',
                      textAlign: TextAlign.center,
                      style: AppTheme.editorialTitle(
                        fontSize: titleSize,
                        color: AppColors.riauForest,
                      ),
                    ),
                    SizedBox(height: compact ? 4 : 6),
                    Text(
                      'Panduan 12 Kabupaten & Kota di Provinsi Riau',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 18 : 28),

                // Kartu form login Material 3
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
                          Text(
                            'Masuk ke akun',
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Kolom Email
                          Text(
                            'Email',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: _isLoading
                                  ? colorScheme.outline
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const Key('login_email_field'),
                            controller: _emailController,
                            enabled: !_isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: validateEmail,
                            decoration: _buildInputDecoration(
                              context: context,
                              hintText: 'admin@jelajahriau.id',
                              prefixIcon: Icons.mail_outline,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Kolom Password dengan ikon mata
                          Text(
                            'Password',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: _isLoading
                                  ? colorScheme.outline
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const Key('login_password_field'),
                            controller: _passwordController,
                            enabled: !_isLoading,
                            obscureText: _sembunyikanPassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) {
                              if (!_isLoading) {
                                _handleLogin();
                              }
                            },
                            validator: validatePassword,
                            decoration: _buildInputDecoration(
                              context: context,
                              hintText: 'Masukkan password',
                              prefixIcon: Icons.lock_outline,
                              suffixIcon: IconButton(
                                key: const Key('login_password_eye_btn'),
                                tooltip: _sembunyikanPassword
                                    ? 'Tampilkan password'
                                    : 'Sembunyikan password',
                                icon: Icon(
                                  _sembunyikanPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                  color: _isLoading
                                      ? colorScheme.outline
                                      : colorScheme.onSurfaceVariant,
                                ),
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                        setState(() {
                                          _sembunyikanPassword =
                                              !_sembunyikanPassword;
                                        });
                                      },
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Tombol Masuk (nonaktif + spinner saat loading 1 detik)
                          SizedBox(
                            height: 50,
                            child: FilledButton(
                              key: const Key('login_submit_btn'),
                              onPressed: _isLoading ? null : _handleLogin,
                              style: FilledButton.styleFrom(
                                shape: const StadiumBorder(),
                              ),
                              child: _isLoading
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Text('Memproses...'),
                                      ],
                                    )
                                  : const Text('Masuk'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Tautan menuju layar Registrasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun?',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      key: const Key('login_to_register_btn'),
                      onPressed: _isLoading ? null : _bukaRegistrasi,
                      child: Text(
                        'Daftar',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _isLoading
                              ? colorScheme.outline
                              : colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
