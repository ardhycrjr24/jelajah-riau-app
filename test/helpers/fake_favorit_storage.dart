// test/helpers/fake_favorit_storage.dart
// Implementasi FavoritStorage in-memory HANYA untuk pengujian otomatis di Dart VM.
// Pengujian dengan fake ini BUKAN bukti bahwa SQLite native (sqflite) berfungsi di Android.

import 'dart:async';

import 'package:jelajah_riau/data/db_helper.dart';

/// Penyimpanan favorit in-memory khusus unit/widget test di Dart VM.
class FakeFavoritStorage implements FavoritStorage {
  final Set<int> _data;

  bool failLoad;
  bool failAdd;
  bool failRemove;
  Duration? loadDelay;
  Duration? writeDelay;
  Completer<void>? loadCompleter;
  Completer<void>? writeCompleter;

  int semuaIdCalls = 0;
  int tambahCalls = 0;
  int hapusCalls = 0;

  FakeFavoritStorage({
    Set<int>? initialIds,
    this.failLoad = false,
    this.failAdd = false,
    this.failRemove = false,
    this.loadDelay,
    this.writeDelay,
    this.loadCompleter,
    this.writeCompleter,
  }) : _data = <int>{...?initialIds};

  Set<int> get snapshot => Set.unmodifiable(_data);

  @override
  Future<Set<int>> semuaId() async {
    semuaIdCalls++;
    final completer = loadCompleter;
    if (completer != null) {
      await completer.future;
    }
    final delay = loadDelay;
    if (delay != null) {
      await Future<void>.delayed(delay);
    }
    if (failLoad) {
      throw Exception('Simulasi kegagalan membaca SQLite');
    }
    return Set<int>.from(_data);
  }

  @override
  Future<void> tambah(int id) async {
    tambahCalls++;
    final completer = writeCompleter;
    if (completer != null) {
      await completer.future;
    }
    final delay = writeDelay;
    if (delay != null) {
      await Future<void>.delayed(delay);
    }
    if (failAdd) {
      throw Exception('Simulasi kegagalan menambah ke SQLite');
    }
    _data.add(id);
  }

  @override
  Future<void> hapus(int id) async {
    hapusCalls++;
    final completer = writeCompleter;
    if (completer != null) {
      await completer.future;
    }
    final delay = writeDelay;
    if (delay != null) {
      await Future<void>.delayed(delay);
    }
    if (failRemove) {
      throw Exception('Simulasi kegagalan menghapus dari SQLite');
    }
    _data.remove(id);
  }
}
