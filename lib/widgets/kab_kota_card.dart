// lib/widgets/kab_kota_card.dart
// Kartu reusable untuk menampilkan satu item kabupaten/kota di daftar.

import 'package:flutter/material.dart';

import '../models/kab_kota.dart';

/// Kartu kabupaten/kota berbasis Material 3 (`Card` + `ListTile`).
/// Menampilkan huruf awal di `CircleAvatar`, nama wilayah, jenis & ibu kota,
/// serta ikon panah kanan sebagai penanda dapat diketuk.
class KabKotaCard extends StatelessWidget {
  final KabKota kabKota;
  final VoidCallback onTap;

  const KabKotaCard({
    super.key,
    required this.kabKota,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final inisial = kabKota.nama.isNotEmpty
        ? kabKota.nama[0].toUpperCase()
        : '?';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0.5,
      color: colorScheme.surfaceContainerLowest,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Text(
            inisial,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(
          kabKota.nama,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          '${kabKota.jenis} • ${kabKota.ibukota}',
          style: textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: colorScheme.secondary,
        ),
      ),
    );
  }
}
