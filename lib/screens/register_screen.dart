// lib/screens/register_screen.dart
// Layar registrasi akun baru (simulasi tanpa menyimpan data ke database, tahap P9).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../utils/validators.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/jelajah_crest.dart';

/// Layar pendaftaran akun simulasi dengan validasi nama, email, password,
/// dan konfirmasi password menggunakan validator di `lib/utils/validators.dart`.
class RegisterScreen extends StatefulWidget {
  final AuthService? authService;
  final Future<bool> Function(Uri uri, LaunchMode mode)? oauthUrlLauncher;

  const RegisterScreen({
    super.key,
    this.authService,
    this.oauthUrlLauncher,
  });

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

  bool _isSubmitting = false;

  AuthService? get _effectiveAuthService {
    if (widget.authService != null) return widget.authService;
    if (AppConfig.isBackendConfigured) return const AuthService();
    return null;
  }

  /// Memvalidasi form registrasi; jika backend dikonfigurasi kirim ke Better Auth,
  /// jika mode pengembangan lokal jalankan simulasi P9.
  Future<void> _handleDaftar() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final authService = _effectiveAuthService;
    if (authService == null && !AppConfig.allowDummyAuth) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Mode produksi memerlukan konfigurasi API_BASE_URL untuk pendaftaran akun.',
            ),
          ),
        );
      return;
    }

    if (authService != null) {
      setState(() => _isSubmitting = true);
      try {
        final result = await authService.signUpEmailPassword(
          name: _namaController.text.trim(),
          email: _emailController.text.trim().toLowerCase(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              content: Text(result.message),
            ),
          );
        Navigator.pop(context);
      } catch (error) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        final msg = error.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              content: Text(msg),
            ),
          );
      }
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

  Future<void> _handleGoogleSignUp() async {
    if (_isSubmitting) return;
    final authService = _effectiveAuthService;
    if (authService == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            content: const Text(
              'Daftar dengan Google membutuhkan konfigurasi API_BASE_URL & Google OAuth backend.',
            ),
          ),
        );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final uri = await authService.initiateGoogleSignIn();
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final mode = kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication;
      final launcher = widget.oauthUrlLauncher ??
          (Uri target, LaunchMode launchMode) => launchUrl(
                target,
                mode: launchMode,
                webOnlyWindowName: kIsWeb ? '_self' : null,
              );
      final ok = await launcher(uri, mode);
      if (!mounted || ok) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka halaman autentikasi Google.'),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final msg = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(msg),
          ),
        );
    }
  }

  InputDecoration _buildInputDecoration({
    required BuildContext context,
    required String hintText,
    required IconData prefixIcon,
    bool narrowMobile = false,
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
        fontSize: narrowMobile ? 13.5 : null,
      ),
      filled: true,
      fillColor: _isSubmitting
          ? colorScheme.surfaceContainerLow
          : colorScheme.surfaceContainerLowest,
      contentPadding: EdgeInsets.symmetric(
        horizontal: narrowMobile ? 11 : 14,
        vertical: 13,
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 20,
        color: _isSubmitting ? colorScheme.outline : colorScheme.onSurfaceVariant,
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
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final narrowMobile = !isDesktop && MediaQuery.sizeOf(context).width < 360;

    final registerFormContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop) ...[
          const Text(
            'BUAT AKUN PENJELAJAH',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: ConceptBColors.hijauTua,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daftar Jelajah Riau',
            style: AppTheme.editorialTitle(
              fontSize: 28,
              color: ConceptBColors.cokelatArang,
            ),
          ),
          const SizedBox(height: 6),
        ],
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
            padding: EdgeInsets.all(narrowMobile ? 16 : 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Nama Lengkap',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _isSubmitting
                          ? colorScheme.outline
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_nama_field'),
                    controller: _namaController,
                    enabled: !_isSubmitting,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: validateNama,
                    decoration: _buildInputDecoration(
                      context: context,
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icons.person_outline,
                      narrowMobile: narrowMobile,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Email',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _isSubmitting
                          ? colorScheme.outline
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_email_field'),
                    controller: _emailController,
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: validateEmail,
                    decoration: _buildInputDecoration(
                      context: context,
                      hintText: 'nama@email.com',
                      prefixIcon: Icons.mail_outline,
                      narrowMobile: narrowMobile,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Password',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _isSubmitting
                          ? colorScheme.outline
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_password_field'),
                    controller: _passwordController,
                    enabled: !_isSubmitting,
                    obscureText: _sembunyikanPassword,
                    textInputAction: TextInputAction.next,
                    validator: validatePassword,
                    decoration: _buildInputDecoration(
                      context: context,
                      hintText: 'Masukkan password',
                      helperText: 'Minimal 6 karakter',
                      prefixIcon: Icons.lock_outline,
                      narrowMobile: narrowMobile,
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
                          color: _isSubmitting
                              ? colorScheme.outline
                              : colorScheme.onSurfaceVariant,
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _sembunyikanPassword = !_sembunyikanPassword;
                                });
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Konfirmasi Password',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _isSubmitting
                          ? colorScheme.outline
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('register_konfirmasi_field'),
                    controller: _konfirmasiController,
                    enabled: !_isSubmitting,
                    obscureText: _sembunyikanKonfirmasi,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) {
                      if (!_isSubmitting) {
                        _handleDaftar();
                      }
                    },
                    validator: (value) => validateKonfirmasiPassword(
                      value,
                      _passwordController.text,
                    ),
                    decoration: _buildInputDecoration(
                      context: context,
                      hintText: 'Ulangi password',
                      prefixIcon: Icons.lock_outline,
                      narrowMobile: narrowMobile,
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
                          color: _isSubmitting
                              ? colorScheme.outline
                              : colorScheme.onSurfaceVariant,
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _sembunyikanKonfirmasi =
                                      !_sembunyikanKonfirmasi;
                                });
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      key: const Key('register_submit_btn'),
                      onPressed: _isSubmitting ? null : _handleDaftar,
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      child: _isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                          : const Text('Daftar'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Expanded(
                        child: Divider(color: ConceptBColors.hairlineRule),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'atau',
                          style: TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 12,
                            color: ConceptBColors.mutedBrownInkAA,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: ConceptBColors.hairlineRule),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GoogleSignInButton(
                    key: const Key('register_google_btn'),
                    label: 'Daftar dengan Google',
                    onPressed: _isSubmitting ? null : _handleGoogleSignUp,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Sudah punya akun?',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(
              key: const Key('register_to_login_btn'),
              onPressed: _isSubmitting ? null : () => Navigator.pop(context),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
              ),
              child: Text(
                'Masuk',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color:
                      _isSubmitting ? colorScheme.outline : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (isDesktop) {
      final screenSize = MediaQuery.sizeOf(context);
      final isLarge = screenSize.width >= ResponsiveLayout.largeDesktopBreakpoint;
      final isShortLaptop = screenSize.height < 800;

      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Row(
          key: const Key('register_desktop_split'),
          children: [
            Expanded(
              flex: isLarge ? 45 : 44,
              child: Container(
                color: ConceptBColors.hijauTua,
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isLarge ? 500 : 440,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isLarge ? 44 : 36,
                              vertical: isShortLaptop ? 22 : 36,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                JelajahCrest(size: isShortLaptop ? 56 : 66),
                                const SizedBox(height: 12),
                                Text(
                                  'Catat Jejak Wisata di Bumi Lancang Kuning',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.editorialTitle(
                                    fontSize: isLarge ? 36 : 30,
                                    color: ConceptBColors.warmWhite,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Daftar untuk menyimpan wilayah favorit dan mengelola profil lintas perangkat.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 14,
                                    height: 1.5,
                                    color: Color(0xFFD7E4DE),
                                  ),
                                ),
                                SizedBox(height: isShortLaptop ? 16 : 24),
                                Flexible(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: isLarge ? 420 : 380,
                                      maxHeight: isShortLaptop
                                          ? 260
                                          : (isLarge ? 380 : 340),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(150),
                                          topRight: Radius.circular(150),
                                          bottomLeft: Radius.circular(14),
                                          bottomRight: Radius.circular(14),
                                        ),
                                        border: Border.all(
                                          color: ConceptBColors.emasSongket,
                                          width: 2,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Image.asset(
                                        'assets/images/siak-istana-sri-indrapura.jpg',
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 8,
                      width: double.infinity,
                      color: ConceptBColors.emasSongket,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: isLarge ? 55 : 56,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLarge ? 56 : 40,
                    vertical: isShortLaptop ? 16 : 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: registerFormContent,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: ConceptBColors.ivoryBg,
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
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              narrowMobile ? 14 : 20,
              8,
              narrowMobile ? 14 : 20,
              24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: registerFormContent,
            ),
          ),
        ),
      ),
    );
  }
}
