// lib/screens/edit_profil_screen.dart
// Layar ubah nama tampilan pengguna (tahap P10) yang mengembalikan nama baru via Navigator.pop.

import 'package:flutter/material.dart';

import '../utils/validators.dart';

/// Form ubah nama tampilan dengan satu `TextFormField` menggunakan `validateNama`.
/// Menekan Simpan mengembalikan nama baru (sudah di-trim) via `Navigator.pop(context, namaBaru)`.
/// Menekan tombol kembali tanpa menyimpan mengembalikan `null` secara aman.
class EditProfilScreen extends StatefulWidget {
  final String nama;

  const EditProfilScreen({
    super.key,
    required this.nama,
  });

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.nama);
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  /// Memvalidasi nama lalu mengembalikan hasil yang sudah di-trim ke `ProfilScreen`.
  void _handleSimpan() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.pop(context, _namaController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Nama',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Card(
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
                      'Nama Tampilan',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('edit_profil_nama_field'),
                      controller: _namaController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleSimpan(),
                      validator: validateNama,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama tampilan',
                        hintStyle: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.outline,
                        ),
                        filled: true,
                        fillColor: colorScheme.surfaceContainerLowest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.person_outline,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.error,
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.error,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Wajib diisi, minimal 3 karakter. Tekan kembali jika ingin membatalkan perubahan.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        key: const Key('edit_profil_simpan_btn'),
                        onPressed: _handleSimpan,
                        style: FilledButton.styleFrom(
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
