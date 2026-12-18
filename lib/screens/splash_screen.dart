// lib/screens/splash_screen.dart
// Splash Screen Flutter Animated V2.1 — foto Pantai Pesona, crest Lancang Kuning,
// ornamen pucuk rebung, dan transisi tenang menuju LoginScreen.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/jelajah_crest.dart';
import 'login_screen.dart';

/// Splash pembuka Jelajah Riau V2.1.
///
/// Komposisi mengikuti master FigCraft V2.1: foto Pantai Pesona, scrim hijau
/// hutan, crest Lancang Kuning, wordmark Playfair Display, motif pucuk rebung,
/// tagline, keterangan lokasi, dan progress intro. Durasi total dibatasi
/// 1,25 detik sebelum transisi fade ke [LoginScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1250),
    this.waitForFirstFrame = true,
  });

  /// Durasi animasi intro. Dapat diperpendek oleh pengujian bila diperlukan.
  final Duration duration;

  /// Menunggu frame Flutter pertama benar-benar ter-rasterisasi sebelum
  /// memulai intro. Pada cold start debug, engine dapat membutuhkan lebih dari
  /// satu detik untuk frame pertama; tanpa penantian ini native splash menutupi
  /// seluruh intro. Pengujian widget memakai `false` karena binding pengujian
  /// tidak pernah melaporkan rasterisasi.
  final bool waitForFirstFrame;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _goToLogin();
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _startIntro();
  }

  /// Memulai intro setelah frame Flutter pertama ter-rasterisasi agar native
  /// splash Android tidak menutupi animasi. Jeda pendek memberi ruang bagi
  /// animasi keluar splash bawaan sistem.
  void _startIntro() {
    if (!widget.waitForFirstFrame) {
      _beginAnimation();
      return;
    }

    // Pada Flutter Web tidak ada native splash Android, dan
    // `waitUntilFirstFrameRasterized` dapat tertunda bila font lokal/cache
    // selesai dimuat sebelum frame pertama. Mulai intro segera sesudah frame
    // pertama selesai di-layout pada Web.
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _beginAnimation();
      });
      return;
    }

    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
      if (!mounted) return;
      Future<void>.delayed(const Duration(milliseconds: 120)).then((_) {
        if (!mounted) return;
        _beginAnimation();
      });
    });
  }

  void _beginAnimation() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.value = 1;
      _goToLogin();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Transisi ke LoginScreen hanya sekali, termasuk saat widget rebuild.
  void _goToLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;

    // Kembalikan ikon status bar menjadi gelap agar terbaca di LoginScreen
    // yang memakai permukaan ivory.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: ConceptBColors.ivoryBg,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
                systemNavigationBarColor: ConceptBColors.ivoryBg,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
              child: LoginScreen(),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    );
  }

  /// Animasi berbasis interval pada satu controller agar seluruh elemen
  /// bergerak dalam satu timeline yang hemat.
  Animation<double> _interval(
    double begin,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    return _controller.drive(
      CurveTween(curve: Interval(begin, end, curve: curve)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF122922),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.riauForest,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final width = constraints.maxWidth;

            // Skala mengikuti tinggi layar referensi 852 dp, dengan batas agar
            // tetap proporsional pada layar pendek maupun tinggi.
            final scale = (height / 852).clamp(0.72, 1.08).toDouble();
            final contentWidth = math.min(width * 0.86, 337 * scale);

            // Posisi mengikuti master V2.1, tetapi tetap menghormati SafeArea
            // perangkat ber-notch dan navigation bar.
            final lockupTop = math.max(height * 0.218, media.padding.top + 20);
            final bottomAnchor = math.max(
              height * 0.101,
              media.padding.bottom + 18,
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.riauForest),
                _buildPhoto(),
                _buildScrim(),
                Positioned(
                  top: lockupTop,
                  left: 0,
                  right: 0,
                  child: _buildLockup(scale, contentWidth),
                ),
                Positioned(
                  bottom: bottomAnchor,
                  left: 0,
                  right: 0,
                  child: _buildBottomAnchor(scale, contentWidth),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Foto autentik Pantai Pesona, Pulau Rupat (aset V2.1 asli).
  Widget _buildPhoto() {
    final opacity = _interval(0, 0.36, Curves.easeOut);

    return FadeTransition(
      opacity: opacity,
      child: Image.asset(
        'assets/images/bengkalis-pantai-pesona-rupat.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.center,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) {
          return const ColoredBox(color: AppColors.riauForest);
        },
      ),
    );
  }

  /// Scrim hijau hutan dengan rentang gelap-terang-gelap sesuai spesifikasi
  /// V2.1, sehingga teks tetap kontras tanpa menutup detail foto.
  Widget _buildScrim() {
    final opacity = _interval(0.02, 0.4, Curves.easeOut);

    return IgnorePointer(
      child: FadeTransition(
        opacity: opacity,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xEB193C33),
                Color(0xC21D463B),
                Color(0x4D193C33),
                Color(0xA816332B),
                Color(0xF2122922),
              ],
              stops: [0, 0.36, 0.60, 0.79, 1],
            ),
          ),
        ),
      ),
    );
  }

  /// Lockup editorial tengah-atas: crest, wordmark, motif, lalu tagline.
  Widget _buildLockup(double scale, double width) {
    final crestOpacity = _interval(0.08, 0.5);
    final titleOpacity = _interval(0.2, 0.66);
    final taglineOpacity = _interval(0.32, 0.74);
    final motifProgress = _interval(0.28, 0.64);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _AnimatedIn(
          animation: crestOpacity,
          offsetY: 10 * scale,
          scaleFrom: 0.9,
          child: JelajahCrest(size: 112 * scale),
        ),
        SizedBox(height: 13 * scale),
        _AnimatedIn(
          animation: titleOpacity,
          offsetY: 8 * scale,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Jelajah Riau',
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.editorialFontFamily,
                  fontFamilyFallback: const ['Roboto'],
                  fontSize: 36 * scale,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: AppColors.gading,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 13 * scale),
        AnimatedBuilder(
          animation: motifProgress,
          builder: (context, child) {
            return Transform.scale(
              scaleX: motifProgress.value,
              alignment: Alignment.center,
              child: Opacity(
                opacity: motifProgress.value.clamp(0, 1).toDouble(),
                child: child,
              ),
            );
          },
          child: Image.asset(
            'assets/images/splash-motif.png',
            width: 176 * scale,
            height: 12 * scale,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
        ),
        SizedBox(height: 13 * scale),
        _AnimatedIn(
          animation: taglineOpacity,
          offsetY: 8 * scale,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 280 * scale),
            child: Text(
              'Temukan Pesona Bumi Lancang Kuning',
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 14.5 * scale,
                height: 1.25,
                fontWeight: FontWeight.w400,
                color: const Color(0xEEF5F0E5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Jangkar bawah: keterangan lokasi, progress intro, dan label provinsi.
  Widget _buildBottomAnchor(double scale, double width) {
    final opacity = _interval(0.5, 0.88);

    return _AnimatedIn(
      animation: opacity,
      offsetY: 10 * scale,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Text(
              'Pantai Pesona, Pulau Rupat · Kabupaten Bengkalis',
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 11 * scale,
                height: 1.25,
                fontWeight: FontWeight.w400,
                color: const Color(0xC4F5F0E5),
              ),
            ),
          ),
          SizedBox(height: 11 * scale),
          _buildProgress(scale),
          SizedBox(height: 11 * scale),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '12 KABUPATEN & KOTA · PROVINSI RIAU',
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: const ['Roboto'],
                  fontSize: 10 * scale,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: const Color(0xE6E6D3A3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Progress tipis 132 × 3 dp, terisi mengikuti durasi intro 1,25 detik.
  Widget _buildProgress(double scale) {
    final width = 132 * scale;
    final height = 3 * scale;

    return Semantics(
      label: 'Memuat aplikasi',
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: ColoredBox(
            color: const Color(0x33F5F0E5),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final progress = Curves.easeInOutCubic.transform(
                  _controller.value,
                );
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: width * progress,
                    height: height,
                    decoration: BoxDecoration(
                      color: AppColors.lancangGold,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Entrance fade + geser vertikal + skala opsional dalam satu widget.
class _AnimatedIn extends StatelessWidget {
  const _AnimatedIn({
    required this.animation,
    required this.child,
    this.offsetY = 0,
    this.scaleFrom = 1,
  });

  final Animation<double> animation;
  final Widget child;
  final double offsetY;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = animation.value.clamp(0, 1).toDouble();
        final scale = scaleFrom + (1 - scaleFrom) * value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - value)),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: child,
    );
  }
}
