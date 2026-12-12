import 'package:flutter/material.dart';

import '../../database_helper.dart';
import '../../models.dart';
import '../matkul_cache.dart';

/// Hari kuliah. Urutannya sama dengan urutan tab di layar Jadwal.
const List<String> daftarHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
];

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Contoh: 2026-12-07 -> "07 Desember 2026".
String formatTanggal(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_namaBulan[d.month - 1]} ${d.year}';

/// "10:30" -> 630 (menit sejak tengah malam).
int jamKeMenit(String jam) {
  final bagian = jam.split(':');
  return int.parse(bagian[0]) * 60 + int.parse(bagian[1]);
}

/// TimeOfDay(10, 5) -> "10:05".
String formatJam(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Tambahan untuk model [Jadwal] milik Reyhan: jam dalam satuan menit.
extension JadwalWaktu on Jadwal {
  int get menitMulai => jamKeMenit(jamMulai);
  int get menitSelesai => jamKeMenit(jamSelesai);
}

/// Mengambil dan menyimpan data jadwal ke tabel `jadwal` (SQLite).
class JadwalStore extends ChangeNotifier {
  JadwalStore._();
  static final JadwalStore instance = JadwalStore._();

  List<Jadwal> _data = [];
  bool dimuat = false;

  /// Muat ulang jadwal (dan daftar mata kuliah) dari database.
  Future<void> muat() async {
    final d = await DB.db;
    await MatkulCache.muat();
    final baris = await d.query('jadwal');
    _data = baris.map(Jadwal.fromMap).toList();
    dimuat = true;
    notifyListeners();
  }

  /// Jadwal pada satu hari, urut dari jam paling pagi.
  List<Jadwal> untukHari(String hari) {
    final hasil = _data.where((j) => j.hari == hari).toList();
    hasil.sort((a, b) => a.menitMulai.compareTo(b.menitMulai));
    return hasil;
  }

  Future<void> tambah(Jadwal j) async {
    final d = await DB.db;
    await d.insert('jadwal', j.toMap());
    await muat();
  }

  Future<void> ubah(Jadwal j) async {
    final d = await DB.db;
    await d.update('jadwal', j.toMap(), where: 'id = ?', whereArgs: [j.id]);
    await muat();
  }

  Future<void> hapus(int id) async {
    final d = await DB.db;
    await d.delete('jadwal', where: 'id = ?', whereArgs: [id]);
    await muat();
  }
}
