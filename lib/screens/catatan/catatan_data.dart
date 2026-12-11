import 'package:flutter/foundation.dart';

// SEMENTARA: daftar mata kuliah masih dari file Jadwal.
// Nanti diganti dengan data tabel `mata_kuliah` milik Reyhan.
import '../jadwal/jadwal_data.dart';

/// Tanggal hari ini dalam format "yyyy-MM-dd" (disimpan sebagai teks).
String tanggalHariIniIso() {
  final n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
      '${n.day.toString().padLeft(2, '0')}';
}

/// Satu baris pada tabel `catatan`.
///
/// Nama kunci di [toMap] mengikuti usulan skema:
/// id, mata_kuliah_id, judul, isi, tanggal.
class CatatanItem {
  final int? id;
  final int matkulId;
  final String judul;
  final String isi;
  final String tanggal; // format "yyyy-MM-dd"

  const CatatanItem({
    this.id,
    required this.matkulId,
    required this.judul,
    required this.isi,
    required this.tanggal,
  });

  CatatanItem copyWith({int? id}) => CatatanItem(
        id: id ?? this.id,
        matkulId: matkulId,
        judul: judul,
        isi: isi,
        tanggal: tanggal,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'mata_kuliah_id': matkulId,
        'judul': judul,
        'isi': isi,
        'tanggal': tanggal,
      };

  factory CatatanItem.fromMap(Map<String, Object?> map) => CatatanItem(
        id: map['id'] as int?,
        matkulId: map['mata_kuliah_id'] as int,
        judul: map['judul'] as String,
        isi: map['isi'] as String,
        tanggal: map['tanggal'] as String,
      );
}

/// Kumpulan catatan milik satu mata kuliah.
class KelompokCatatan {
  final int matkulId;
  final List<CatatanItem> catatan;

  const KelompokCatatan(this.matkulId, this.catatan);
}

/// Penyimpanan SEMENTARA di memori, supaya tampilan bisa langsung dicoba.
///
/// Nanti isi [kelompok], [tambah], [ubah], dan [hapus] diganti dengan
/// pemanggilan database SQLite milik Reyhan. Layar tidak perlu diubah.
class CatatanStore extends ChangeNotifier {
  CatatanStore._();
  static final CatatanStore instance = CatatanStore._();

  int _idBerikut = 7;

  final List<CatatanItem> _data = [
    const CatatanItem(
      id: 1,
      matkulId: 1,
      judul: 'Navigasi Flutter',
      isi: 'Rute antarhalaman dan cara mengirim data memakai Navigator.push '
          'dan Navigator.pop.',
      tanggal: '2026-12-09',
    ),
    const CatatanItem(
      id: 2,
      matkulId: 1,
      judul: 'State Management',
      isi: 'setState untuk state lokal. Provider memakai ChangeNotifier agar '
          'hanya widget yang membutuhkan yang dibangun ulang.',
      tanggal: '2026-12-07',
    ),
    const CatatanItem(
      id: 3,
      matkulId: 2,
      judul: 'Praproses Data',
      isi: 'Tangani data kosong, hapus duplikat, dan normalisasi fitur '
          'sebelum masuk ke tahap pemodelan.',
      tanggal: '2026-12-08',
    ),
    const CatatanItem(
      id: 4,
      matkulId: 3,
      judul: 'Kode Etik Profesi',
      isi: 'Prinsip tanggung jawab, kejujuran, dan perlindungan privasi '
          'pengguna dalam pekerjaan profesional.',
      tanggal: '2026-12-05',
    ),
    const CatatanItem(
      id: 5,
      matkulId: 4,
      judul: 'Dasar Smart Contract',
      isi: 'Fungsi kontrak pintar, biaya transaksi (gas), dan eksekusi '
          'otomatis di atas blockchain.',
      tanggal: '2026-12-04',
    ),
    const CatatanItem(
      id: 6,
      matkulId: 5,
      judul: 'Uji Usabilitas',
      isi: 'Skenario uji dan metrik evaluasi desain: waktu menyelesaikan '
          'tugas, tingkat kesalahan, dan kepuasan pengguna.',
      tanggal: '2026-12-03',
    ),
  ];

  int get jumlah => _data.length;

  /// Catatan dikelompokkan per mata kuliah. Mata kuliah tanpa catatan
  /// tidak ditampilkan. Catatan terbaru ada di atas.
  List<KelompokCatatan> kelompok() {
    final hasil = <KelompokCatatan>[];
    for (final m in matkulContoh) {
      final daftar = _data.where((c) => c.matkulId == m.id).toList();
      if (daftar.isEmpty) {
        continue;
      }
      daftar.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      hasil.add(KelompokCatatan(m.id, daftar));
    }
    return hasil;
  }

  void tambah(CatatanItem item) {
    _data.add(item.copyWith(id: _idBerikut++));
    notifyListeners();
  }

  void ubah(CatatanItem item) {
    final indeks = _data.indexWhere((c) => c.id == item.id);
    if (indeks == -1) {
      return;
    }
    _data[indeks] = item;
    notifyListeners();
  }

  void hapus(int id) {
    _data.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
