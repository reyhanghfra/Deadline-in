import 'package:flutter/material.dart';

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

/// Data mata kuliah yang dibutuhkan layar Jadwal.
///
/// SEMENTARA: nanti diganti dengan data dari tabel `mata_kuliah`
/// milik Reyhan (nama, dosen, warna).
class MatkulOpsi {
  final int id;
  final String nama;
  final String dosen;
  final Color warna;

  const MatkulOpsi({
    required this.id,
    required this.nama,
    required this.dosen,
    required this.warna,
  });
}

const List<MatkulOpsi> matkulContoh = [
  MatkulOpsi(
    id: 1,
    nama: 'Pemrograman Mobile',
    dosen: 'Purwantoro, S.Kom., M.Kom.',
    warna: Color(0xFF4F46E5),
  ),
  MatkulOpsi(
    id: 2,
    nama: 'Data Mining',
    dosen: 'Betha Nurina Sari, S.Kom., M.Kom.',
    warna: Color(0xFF0891B2),
  ),
  MatkulOpsi(
    id: 3,
    nama: 'Etika Profesi',
    dosen: 'Aries Suharho, S.Si., M.Kom',
    warna: Color(0xFFF59E0B),
  ),
  MatkulOpsi(
    id: 4,
    nama: 'Blockchain',
    dosen: 'Adhi Rizal, S.Pd., M.T.',
    warna: Color(0xFF9333EA),
  ),
  MatkulOpsi(
    id: 5,
    nama: 'Interaksi Manusia & Komputer',
    dosen: 'Garno, M.Kom',
    warna: Color(0xFFE11D48),
  ),
];

MatkulOpsi cariMatkul(int id) => matkulContoh.firstWhere(
      (m) => m.id == id,
      orElse: () => matkulContoh.first,
    );

/// Satu baris pada tabel `jadwal`.
///
/// Nama kunci di [toMap] mengikuti usulan skema:
/// id, mata_kuliah_id, hari, jam_mulai, jam_selesai, ruangan.
class JadwalItem {
  final int? id;
  final int matkulId;
  final String hari;
  final String jamMulai; // format "HH:mm"
  final String jamSelesai; // format "HH:mm"
  final String ruangan;

  const JadwalItem({
    this.id,
    required this.matkulId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruangan,
  });

  int get menitMulai => jamKeMenit(jamMulai);
  int get menitSelesai => jamKeMenit(jamSelesai);

  JadwalItem copyWith({int? id}) => JadwalItem(
        id: id ?? this.id,
        matkulId: matkulId,
        hari: hari,
        jamMulai: jamMulai,
        jamSelesai: jamSelesai,
        ruangan: ruangan,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'mata_kuliah_id': matkulId,
        'hari': hari,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'ruangan': ruangan,
      };

  factory JadwalItem.fromMap(Map<String, Object?> map) => JadwalItem(
        id: map['id'] as int?,
        matkulId: map['mata_kuliah_id'] as int,
        hari: map['hari'] as String,
        jamMulai: map['jam_mulai'] as String,
        jamSelesai: map['jam_selesai'] as String,
        ruangan: map['ruangan'] as String,
      );
}

/// Penyimpanan SEMENTARA di memori, supaya tampilan bisa langsung dicoba.
///
/// Nanti isi fungsi [untukHari], [tambah], [ubah], dan [hapus] diganti
/// dengan pemanggilan database SQLite milik Reyhan. Layar tidak perlu diubah.
class JadwalStore extends ChangeNotifier {
  JadwalStore._();
  static final JadwalStore instance = JadwalStore._();

  int _idBerikut = 7;

  final List<JadwalItem> _data = [
    const JadwalItem(
      id: 1,
      matkulId: 4,
      hari: 'Senin',
      jamMulai: '07:30',
      jamSelesai: '10:00',
      ruangan: 'Lab Lanjut 2',
    ),
    const JadwalItem(
      id: 2,
      matkulId: 2,
      hari: 'Senin',
      jamMulai: '10:00',
      jamSelesai: '12:30',
      ruangan: 'Lab Lanjut 2',
    ),
    const JadwalItem(
      id: 3,
      matkulId: 1,
      hari: 'Senin',
      jamMulai: '12:30',
      jamSelesai: '15:00',
      ruangan: 'Lab Lanjut 1',
    ),
    const JadwalItem(
      id: 4,
      matkulId: 3,
      hari: 'Selasa',
      jamMulai: '08:00',
      jamSelesai: '09:40',
      ruangan: 'Fasilkom 4.78-4',
    ),
    const JadwalItem(
      id: 5,
      matkulId: 5,
      hari: 'Rabu',
      jamMulai: '10:00',
      jamSelesai: '12:30',
      ruangan: 'Fasilkom 3.12',
    ),
    const JadwalItem(
      id: 6,
      matkulId: 1,
      hari: 'Kamis',
      jamMulai: '13:00',
      jamSelesai: '15:30',
      ruangan: 'Lab Lanjut 1',
    ),
  ];

  /// Jadwal pada satu hari, urut dari jam paling pagi.
  List<JadwalItem> untukHari(String hari) {
    final hasil = _data.where((j) => j.hari == hari).toList();
    hasil.sort((a, b) => a.menitMulai.compareTo(b.menitMulai));
    return hasil;
  }

  void tambah(JadwalItem item) {
    _data.add(item.copyWith(id: _idBerikut++));
    notifyListeners();
  }

  void ubah(JadwalItem item) {
    final indeks = _data.indexWhere((j) => j.id == item.id);
    if (indeks == -1) {
      return;
    }
    _data[indeks] = item;
    notifyListeners();
  }

  void hapus(int id) {
    _data.removeWhere((j) => j.id == id);
    notifyListeners();
  }
}
