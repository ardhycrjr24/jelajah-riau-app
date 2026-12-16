// lib/widgets/profil/desktop_profil_layout.dart
// Ruang kerja Profil & Pengaturan Akun khusus Desktop Web (>= 1024 px) dan Tablet (600–1023 px):
// Memisahkan kartu identitas penjelajah (kiri) dari panel pengaturan identitas & keamanan sesi (kanan)
// dengan penyelarasan grid horizontal yang konsisten terhadap Desktop Navigation & Favorit.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/kab_kota_data.dart';
import '../../providers/favorit_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';

/// Tata letak dua kolom terpisah untuk halaman Profil pada Desktop dan Tablet.
class DesktopProfilLayout extends StatelessWidget {
  final String nama;
  final String email;
  final bool isDesktop;
  final VoidCallback onEditNama;
  final VoidCallback onKeluar;

  const DesktopProfilLayout({
    super.key,
    required this.nama,
    required this.email,
    required this.isDesktop,
    required this.onEditNama,
    required this.onKeluar,
  });

  static const _cardShadow = [
    BoxShadow(
      color: Color(0x0B172722),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLargeDesktop =
        screenWidth >= ResponsiveLayout.largeDesktopBreakpoint;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(screenWidth);
    final hPad = ResponsiveLayout.horizontalPaddingFor(screenWidth);
    final inisial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';

    int? favoritCount;
    try {
      favoritCount = context.select<FavoritProvider, int>(
        (provider) => provider.ids.length,
      );
    } catch (_) {
      favoritCount = null;
    }

    final cardDecoration = BoxDecoration(
      color: ConceptBColors.warmWhite,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: ConceptBColors.hairlineRule),
      boxShadow: _cardShadow,
    );

    final identityPanel = Container(
      decoration: cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Kartu Identitas — hijau Melayu halus + aksen tipis Emas Songket
          Container(
            height: isDesktop ? 54 : 70,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF134234),
                  ConceptBColors.hijauTua,
                ],
              ),
              border: Border(
                bottom: BorderSide(color: ConceptBColors.emasSongket, width: 2),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                if (isDesktop) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: ConceptBColors.emasSongket,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                ],
                const Expanded(
                  child: Text(
                    'KARTU IDENTITAS PENJELAJAH',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Color(0xFFE8D8B0),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 26 : 22,
              isDesktop ? 26 : 24,
              isDesktop ? 26 : 22,
              isDesktop ? 22 : 20,
            ),
            child: Column(
              children: [
                if (isDesktop)
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ConceptBColors.hijauTua,
                      border: Border.all(
                        color: ConceptBColors.emasSongket,
                        width: 1.8,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1C174C3C),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      inisial,
                      style: AppTheme.editorialTitle(
                        fontSize: 28,
                        height: 1.0,
                        color: ConceptBColors.warmWhite,
                      ),
                    ),
                  )
                else
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      inisial,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  nama,
                  key: const Key('profil_nama_text'),
                  textAlign: TextAlign.center,
                  style: AppTheme.editorialTitle(
                    fontSize: isDesktop ? 25 : 24,
                    height: 1.15,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  key: const Key('profil_email_text'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13.5,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
                const SizedBox(height: 22),
                const Divider(height: 1, color: ConceptBColors.hairlineRule),
                _AccountStatLine(
                  label: 'Status Akun',
                  value: 'Aktif · Jelajah Riau',
                  valueColor: isDesktop
                      ? ConceptBColors.hijauTua
                      : colorScheme.primary,
                  leadingDotColor: isDesktop ? ConceptBColors.hijauTua : null,
                ),
                if (favoritCount != null) ...[
                  const Divider(height: 1, color: Color(0xFFEEE5D7)),
                  _AccountStatLine(
                    label: 'Koleksi Favorit',
                    value: '$favoritCount dari ${daftarKabKota.length} Wilayah',
                    valueColor: ConceptBColors.maroonMelayu,
                  ),
                ],
                const Divider(height: 1, color: Color(0xFFEEE5D7)),
                _AccountStatLine(
                  label: 'Cakupan Atlas',
                  value: isDesktop ? '12 Kab/Kota · 3 Koridor' : '12 Wilayah',
                  valueColor: ConceptBColors.cokelatArang,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final editNamaButton = SizedBox(
      height: isDesktop ? 44 : 48,
      child: FilledButton.icon(
        key: const Key('profil_edit_nama_btn'),
        onPressed: onEditNama,
        style: FilledButton.styleFrom(
          backgroundColor: isDesktop
              ? ConceptBColors.hijauTua
              : colorScheme.primary,
          foregroundColor: ConceptBColors.warmWhite,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 22 : 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(Icons.edit_outlined, size: 17),
        label: const Text('Edit Nama'),
      ),
    );

    final keluarButton = SizedBox(
      height: isDesktop ? 44 : 48,
      child: OutlinedButton.icon(
        key: const Key('profil_keluar_btn'),
        onPressed: onKeluar,
        style: OutlinedButton.styleFrom(
          foregroundColor: isDesktop
              ? ConceptBColors.maroonMelayu
              : colorScheme.error,
          backgroundColor: ConceptBColors.warmWhite,
          side: BorderSide(
            color: isDesktop
                ? ConceptBColors.maroonMelayu.withValues(alpha: 0.45)
                : colorScheme.error,
            width: 1.15,
          ),
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 22 : 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 17),
        label: const Text('Keluar'),
      ),
    );

    final settingsPanels = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Panel 1: Pengaturan Identitas
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 28 : 24,
            vertical: isDesktop ? 26 : 24,
          ),
          decoration: cardDecoration,
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PENGATURAN IDENTITAS',
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: ConceptBColors.hijauTua,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Kelola Nama Tampilan Anda',
                            style: AppTheme.editorialTitle(
                              fontSize: 22,
                              height: 1.2,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: const Text(
                              'Nama tampilan digunakan pada profil dan disinkronkan secara otomatis ketika akun produksi aktif. Perubahan langsung tersimpan di perangkat.',
                              style: TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 13.5,
                                height: 1.6,
                                color: ConceptBColors.mutedBrownInkAA,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 28),
                    editNamaButton,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PENGATURAN IDENTITAS',
                      style: TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: ConceptBColors.hijauTua,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kelola Nama Tampilan Anda',
                      style: AppTheme.editorialTitle(
                        fontSize: 22,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nama tampilan digunakan pada profil dan disinkronkan secara otomatis ketika akun produksi aktif. Perubahan langsung tersimpan di perangkat.',
                      style: TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13.5,
                        height: 1.55,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: editNamaButton,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 20),

        // Panel 2: Keamanan & Sesi Akun (dipisahkan visual dari pengaturan profil)
        Container(
          padding: EdgeInsets.fromLTRB(
            isDesktop ? 28 : 24,
            isDesktop ? 26 : 24,
            isDesktop ? 28 : 24,
            isDesktop ? 18 : 20,
          ),
          decoration: cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'KEAMANAN & SESI AKUN',
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: ConceptBColors.maroonMelayu,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Keluar dari Perangkat Ini',
                            style: AppTheme.editorialTitle(
                              fontSize: 21,
                              height: 1.2,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: const Text(
                              'Daftar wilayah favorit Anda tetap aman tersimpan saat keluar. Anda dapat masuk kembali kapan saja menggunakan email atau Google.',
                              style: TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 13.5,
                                height: 1.6,
                                color: ConceptBColors.mutedBrownInkAA,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 28),
                    keluarButton,
                  ],
                )
              else ...[
                const Text(
                  'KEAMANAN & SESI AKUN',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: ConceptBColors.maroonMelayu,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keluar dari Perangkat Ini',
                  style: AppTheme.editorialTitle(
                    fontSize: 20,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Daftar wilayah favorit Anda tetap aman tersimpan saat keluar. Anda dapat masuk kembali kapan saja menggunakan email atau Google.',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13.5,
                    height: 1.55,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: keluarButton,
                ),
              ],
              SizedBox(height: isDesktop ? 22 : 18),
              const Divider(height: 1, color: Color(0xFFEAE0D0)),
              const SizedBox(height: 14),
              const Text(
                'Developer · @ardhycrjr24 · By Anak Terubuk Dev',
                style: TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 11.5,
                  letterSpacing: 0.15,
                  color: AppColors.developerCreditInk,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final identityColumnWidth = isLargeDesktop
        ? 400.0
        : (isDesktop ? 372.0 : 272.0);

    return ColoredBox(
      key: const Key('desktop_profil_workspace'),
      color: ConceptBColors.ivoryBg,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isDesktop ? 34 : 22,
                hPad,
                44,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AREA PERSONAL · IDENTITAS PENJELAJAH',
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
                    'Profil & Pengaturan Akun',
                    style: AppTheme.editorialTitle(
                      fontSize: isDesktop ? 34 : 26,
                      height: 1.15,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
                  if (isDesktop) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Kelola identitas tampilan penjelajah dan keamanan sesi akun Jelajah Riau Anda.',
                      style: TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13.5,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                  ],
                  SizedBox(height: isDesktop ? 26 : 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: identityColumnWidth,
                        child: identityPanel,
                      ),
                      SizedBox(width: isDesktop ? 28 : 20),
                      Expanded(child: settingsPanels),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountStatLine extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color? leadingDotColor;
  final bool isLast;

  const _AccountStatLine({
    required this.label,
    required this.value,
    required this.valueColor,
    this.leadingDotColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12, bottom: isLast ? 2 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 12.5,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leadingDotColor != null) ...[
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: BoxDecoration(
                      color: leadingDotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: const ['Roboto'],
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
