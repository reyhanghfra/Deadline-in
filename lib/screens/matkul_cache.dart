import 'package:flutter/material.dart';

import '../database_helper.dart';
import '../models.dart';

/// Salinan daftar mata kuliah dari database (tabel `mata_kuliah`).
/// Dipakai layar Beranda, Jadwal, dan Catatan untuk menampilkan nama,
/// dosen, dan warna mata kuliah.
class MatkulCache {
  MatkulCache._();

  static List<MataKuliah> semua = [];

  static Future<void> muat() async {
    final d = await DB.db;
    final baris = await d.query('mata_kuliah', orderBy: 'nama COLLATE NOCASE');
    semua = baris.map(MataKuliah.fromMap).toList();
  }

  static MataKuliah? cari(int id) {
    for (final m in semua) {
      if (m.id == id) {
        return m;
      }
    }
    return null;
  }
}

/// Warna mata kuliah (disimpan sebagai angka di database).
/// Dipaksa tidak transparan supaya selalu terlihat.
Color warnaMatkul(MataKuliah? m) =>
    m == null ? const Color(0xFF6B7280) : Color(m.warna | 0xFF000000);
