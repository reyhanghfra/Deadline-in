import 'package:flutter/material.dart';

import '../../database_helper.dart';
import '../../models.dart';
import '../matkul_cache.dart';

/// Kumpulan catatan milik satu mata kuliah.
class KelompokCatatan {
  final int matkulId;
  final List<Catatan> catatan;

  const KelompokCatatan(this.matkulId, this.catatan);
}

/// Mengambil dan menyimpan data catatan ke tabel `catatan` (SQLite).
class CatatanStore extends ChangeNotifier {
  CatatanStore._();
  static final CatatanStore instance = CatatanStore._();

  List<Catatan> _data = [];
  bool dimuat = false;

  /// Muat ulang catatan (dan daftar mata kuliah) dari database.
  Future<void> muat() async {
    final d = await DB.db;
    await MatkulCache.muat();
    final baris = await d.query('catatan');
    _data = baris.map(Catatan.fromMap).toList();
    dimuat = true;
    notifyListeners();
  }

  /// Catatan dikelompokkan per mata kuliah. Mata kuliah tanpa catatan
  /// tidak ditampilkan. Catatan terbaru ada di atas.
  List<KelompokCatatan> kelompok() {
    final hasil = <KelompokCatatan>[];
    for (final m in MatkulCache.semua) {
      final daftar = _data.where((c) => c.matkulId == m.id).toList();
      if (daftar.isEmpty) {
        continue;
      }
      daftar.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      hasil.add(KelompokCatatan(m.id!, daftar));
    }
    return hasil;
  }

  Future<void> tambah(Catatan c) async {
    final d = await DB.db;
    await d.insert('catatan', c.toMap());
    await muat();
  }

  Future<void> ubah(Catatan c) async {
    final d = await DB.db;
    await d.update('catatan', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
    await muat();
  }

  Future<void> hapus(int id) async {
    final d = await DB.db;
    await d.delete('catatan', where: 'id = ?', whereArgs: [id]);
    await muat();
  }
}
