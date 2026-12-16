// lib/screens/login_screen.dart
// Layar autentikasi dummy (P9/P10) dengan validasi form dan simulasi loading 1 detik.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../services/android_auth_callback.dart';
import '../services/auth_service.dart';
import '../services/session_storage.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../utils/validators.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/jelajah_crest.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// Layar masuk Jelajah Riau menggunakan akun dummy:
/// `admin@jelajahriau.id` / `riau123`.
/// Jika login valid, halaman diganti (`pushReplacement`) ke `HomeScreen(email: email)`.
class LoginScreen extends StatefulWidget {
  final AuthService? authService;
  final SessionStorage? sessionStorage;
  final Future<bool> Function(Uri uri, LaunchMode mode)? oauthUrlLauncher;
  final Future<AndroidOAuthCallbackResult?> Function()?
      initialOAuthCallbackProvider;

  const LoginScreen({
    super.key,
    this.authService,
    this.sessionStorage,
    this.oauthUrlLauncher,
    this.initialOAuthCallbackProvider,
  });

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
  bool _callbackListenerActive = false;

  SessionStorage get _effectiveSessionStorage =>
      widget.sessionStorage ?? PlatformSessionStorage.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _periksaErrorVerifikasiDariUrl();
      if (_effectiveAuthService != null) {
        _inisialisasiSesiDanOAuth();
      }
    });
  }

  void _periksaErrorVerifikasiDariUrl() {
    if (!kIsWeb) return;
    final rawError = Uri.base.queryParameters['error']?.trim().toUpperCase();
    if (rawError == null || rawError.isEmpty) return;
    String? message;
    if (rawError == 'INVALID_TOKEN' || rawError == 'TOKEN_EXPIRED') {
      message =
          'Tautan verifikasi tidak valid atau telah kedaluwarsa. Masukkan email Anda lalu kirim ulang verifikasi.';
    } else if (rawError == 'ACCOUNT_NOT_LINKED') {
      message =
          'Email ini sudah terdaftar secara manual dan belum diverifikasi. Verifikasi email terlebih dahulu atau masuk dengan email dan password.';
    } else if (rawError == 'STATE_MISMATCH') {
      message =
          'Sesi autentikasi Google kedaluwarsa. Silakan coba masuk kembali dengan Google.';
    }
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            content: Text(message),
          ),
        );
    }
  }

  Future<void> _kirimUlangVerifikasi(
    String email,
    AuthService authService,
  ) async {
    try {
      await authService.sendVerificationEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            content: const Text(
              'Email verifikasi telah dikirim ulang. Periksa kotak masuk atau folder spam Anda.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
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
  }

  @override
  void dispose() {
    if (_callbackListenerActive) {
      AndroidAuthCallbackBridge.clearListener();
    }
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  AuthService? get _effectiveAuthService {
    if (widget.authService != null) return widget.authService;
    if (AppConfig.isBackendConfigured) return const AuthService();
    return null;
  }

  Future<void> _inisialisasiSesiDanOAuth() async {
    final authService = _effectiveAuthService;
    if (!mounted || authService == null) return;

    if (!kIsWeb) {
      _callbackListenerActive = true;
      AndroidAuthCallbackBridge.registerListener(_handleAndroidOAuthCallback);
      final reader = widget.initialOAuthCallbackProvider ??
          AndroidAuthCallbackBridge.consumeInitialCallback;
      final initialCallback = await reader();
      if (!mounted) return;
      if (initialCallback != null) {
        await _handleAndroidOAuthCallback(initialCallback);
        return;
      }
    }

    await _pulihkanSesiTersimpan(authService);
  }

  Future<void> _pulihkanSesiTersimpan(AuthService authService) async {
    if (!mounted || _isLoading) return;
    if (kIsWeb) {
      final active = await authService.getSession();
      if (!mounted || active == null || active.email.isEmpty) return;
      _masukKeHomeDenganSesi(active, authService);
      return;
    }

    final saved = await _effectiveSessionStorage.readSession();
    if (!mounted || saved == null || saved.token.isEmpty) return;

    final result = await authService.checkSession(bearerToken: saved.token);
    if (!mounted) return;
    if (result.status == SessionCheckStatus.valid &&
        result.session != null &&
        result.session!.email.isNotEmpty) {
      await _effectiveSessionStorage.saveSession(result.session!);
      if (!mounted) return;
      _masukKeHomeDenganSesi(result.session!, authService);
    } else if (result.status == SessionCheckStatus.invalidOrRevoked) {
      await _effectiveSessionStorage.clearSession();
    }
  }

  Future<void> _handleAndroidOAuthCallback(
    AndroidOAuthCallbackResult result,
  ) async {
    final authService = _effectiveAuthService;
    if (!mounted || authService == null || _isLoading) return;

    if (!result.hasToken) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Autentikasi Google tidak selesai. Silakan coba masuk kembali.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final session = await authService.exchangeMobileOneTimeToken(
        result.oneTimeToken!,
      );
      await _effectiveSessionStorage.saveSession(session);
      if (!mounted) return;
      _masukKeHomeDenganSesi(session, authService);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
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

  void _masukKeHomeDenganSesi(AuthSession session, AuthService authService) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(
          email: session.email,
          userId: session.userId,
          initialDisplayName: session.displayName,
          sessionToken: kIsWeb ? null : session.token,
          authService: authService,
          sessionStorage: _effectiveSessionStorage,
        ),
      ),
      (_) => false,
    );
  }

  /// Memvalidasi isian, lalu:
  /// - Jika backend `API_BASE_URL` / `authService` aktif: autentikasi produksi via Better Auth.
  /// - Jika mode pengembangan/uji lokal (bukan produksi): gunakan alur simulasi P9.
  /// - Jika `APP_ENV=production` tanpa `API_BASE_URL`: tolak dummy auth demi keamanan.
  Future<void> _handleLogin() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final authService = _effectiveAuthService;

    if (authService == null && !AppConfig.allowDummyAuth) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Mode produksi memerlukan konfigurasi API_BASE_URL (autentikasi dummy dinonaktifkan).',
            ),
          ),
        );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (authService != null) {
      try {
        final session = await authService.signInEmailPassword(
          email: email,
          password: password,
        );
        final resolvedSession = AuthSession(
          token: session.token,
          userId: session.userId,
          email: session.email.isNotEmpty ? session.email : email,
          displayName: session.displayName,
          emailVerified: session.emailVerified,
        );
        await _effectiveSessionStorage.saveSession(resolvedSession);
        if (!mounted) return;
        _masukKeHomeDenganSesi(resolvedSession, authService);
        return;
      } on EmailNotVerifiedException catch (error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              content: Text(error.message),
              action: SnackBarAction(
                label: 'Kirim Ulang',
                onPressed: () => _kirimUlangVerifikasi(email, authService),
              ),
            ),
          );
        return;
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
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
        return;
      }
    }

    if (AppConfig.allowDummyAuth) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;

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
  }

  /// Membuka layar registrasi akun baru sambil menutup SnackBar lama jika masih tampil.
  void _bukaRegistrasi() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RegisterScreen(authService: widget.authService),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    final authService = _effectiveAuthService;
    if (authService == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            content: const Text(
              'Google Sign-In membutuhkan konfigurasi API_BASE_URL & Google OAuth backend.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final uri = await authService.initiateGoogleSignIn();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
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
      setState(() {
        _isLoading = false;
      });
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
    Widget? suffixIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InputDecoration(
      hintText: hintText,
      hintStyle: textTheme.bodyLarge?.copyWith(
        color: colorScheme.outline,
        fontSize: narrowMobile ? 13.5 : null,
      ),
      filled: true,
      fillColor: _isLoading
          ? colorScheme.surfaceContainerLow
          : colorScheme.surfaceContainerLowest,
      contentPadding: EdgeInsets.symmetric(
        horizontal: narrowMobile ? 11 : 14,
        vertical: 13,
      ),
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
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final compact = screenSize.height < 700;
    final narrowMobile = !isDesktop && screenSize.width < 360;
    final crestSize = math
        .min(screenSize.width * 0.27, screenSize.height * 0.14)
        .clamp(84.0, 112.0)
        .toDouble();
    final titleSize = compact ? 26.0 : 34.0;

    final formColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isDesktop) ...[
          Column(
            children: [
              JelajahCrest(
                key: const Key('login_crest'),
                size: crestSize,
              ),
              SizedBox(height: compact ? 2 : 8),
              Text(
                'Jelajah Riau',
                textAlign: TextAlign.center,
                style: AppTheme.editorialTitle(
                  fontSize: titleSize,
                  color: AppColors.riauForest,
                ),
              ),
              SizedBox(height: compact ? 2 : 6),
              Text(
                'Panduan 12 Kabupaten & Kota di Provinsi Riau',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: compact ? 12.0 : null,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 6 : 24),
        ],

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
            padding: EdgeInsets.symmetric(
              horizontal: (compact || narrowMobile) ? 16 : 20,
              vertical: compact ? 12 : 20,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Masuk ke akun',
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: compact ? 15.5 : 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 16),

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
                  SizedBox(height: compact ? 3 : 6),
                  TextFormField(
                    key: const Key('login_email_field'),
                    controller: _emailController,
                    enabled: !_isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: validateEmail,
                    decoration: _buildInputDecoration(
                      context: context,
                      hintText: 'nama@email.com',
                      prefixIcon: Icons.mail_outline,
                      narrowMobile: narrowMobile,
                    ).copyWith(
                      isDense: compact,
                      contentPadding: compact
                          ? const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 16),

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
                  SizedBox(height: compact ? 3 : 6),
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
                      narrowMobile: narrowMobile,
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
                                  _sembunyikanPassword = !_sembunyikanPassword;
                                });
                              },
                      ),
                    ).copyWith(
                      isDense: compact,
                      contentPadding: compact
                          ? const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 20),

                  // Tombol Masuk (nonaktif + spinner saat loading 1 detik)
                  SizedBox(
                    height: compact ? 42 : 50,
                    child: FilledButton(
                      key: const Key('login_submit_btn'),
                      onPressed: _isLoading ? null : _handleLogin,
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      child: _isLoading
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
                          : const Text('Masuk'),
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 14),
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
                  SizedBox(height: compact ? 6 : 14),
                  GoogleSignInButton(
                    key: const Key('login_google_btn'),
                    label: 'Lanjutkan dengan Google',
                    height: compact ? 40 : ConceptBMetrics.buttonHeight,
                    onPressed: _isLoading ? null : _handleGoogleSignIn,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 4 : 16),

        // Tautan menuju layar Registrasi
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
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
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
              ),
              child: Text(
                'Daftar',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _isLoading ? colorScheme.outline : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (isDesktop) {
      final isLarge = screenSize.width >= ResponsiveLayout.largeDesktopBreakpoint;
      final isShortLaptop = screenSize.height < 800;

      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Row(
          key: const Key('login_desktop_split'),
          children: [
            // Panel Kiri Heritage Hijau Tua (proporsional dari Laptop 1366 hingga Desktop 1920)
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
                              vertical: isShortLaptop ? 24 : 36,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                JelajahCrest(
                                  key: const Key('login_crest'),
                                  size: isShortLaptop ? 64 : 76,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'ATLAS BUDAYA · PROVINSI RIAU',
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.8,
                                    color: Color(0xFFCFE0D8),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Jelajah Riau',
                                  style: AppTheme.editorialTitle(
                                    fontSize: isLarge ? 44 : 38,
                                    color: ConceptBColors.warmWhite,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Panduan 12 Kabupaten & Kota di Provinsi Riau dengan peta interaktif OpenStreetMap dan cuaca aktual.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 14,
                                    height: 1.55,
                                    color: Color(0xFFD7E4DE),
                                  ),
                                ),
                                SizedBox(height: isShortLaptop ? 18 : 28),
                                Flexible(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: isLarge ? 420 : 380,
                                      maxHeight: isShortLaptop
                                          ? 270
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
                                        'assets/images/bengkalis-pantai-pesona-rupat.jpg',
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
            // Panel Kanan Form Workspace Ivory
            Expanded(
              flex: isLarge ? 55 : 56,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLarge ? 56 : 40,
                    vertical: isShortLaptop ? 20 : 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: formColumn,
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: narrowMobile ? 14 : 20,
              vertical: compact ? 14 : 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: formColumn,
            ),
          ),
        ),
      ),
    );
  }
}
