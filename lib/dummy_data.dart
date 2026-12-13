import 'package:sqflite/sqflite.dart';

Future<void> isiDataDummy(Database d) async {
  final n = DateTime.now();
  String waktu(int hari, int jam, [int menit = 0]) =>
      DateTime(n.year, n.month, n.day + hari, jam, menit).toIso8601String();

  const matkul = [
    (
      'Framework Pemrograman Web',
      'IF-301',
      3,
      'Dr. Hendra Gunawan, M.Kom.',
      0xFF3B82F6,
    ),
    ('Blockchain', 'IF-404', 3, 'Adhi Rizal, S.Pd., M.T.', 0xFF22C55E),
    (
      'Komputer dan Masyarakat',
      'IF-206',
      2,
      'Siti Nurhaliza, S.Sos., M.Si.',
      0xFFEF4444,
    ),
    (
      'Pemrograman Berbasis Mobile',
      'IF-401',
      3,
      'Purwantoro, S.Kom., M.Kom.',
      0xFF4F46E5,
    ),
    ('Technopreneur', 'IF-308', 2, 'Rizky Pratama, S.E., M.M.', 0xFFB45309),
    (
      'Data Mining',
      'IF-402',
      3,
      'Betha Nurina Sari, S.Kom., M.Kom.',
      0xFF3B82F6,
    ),
    ('Etika Profesi', 'IF-403', 2, 'Aries Suharho, S.Si., M.Kom', 0xFFF97316),
    ('Cloud Computing', 'IF-407', 3, 'Ir. Budi Wicaksono, M.T.', 0xFF22C55E),
  ];
  final id = <int>[];
  for (final (nama, kode, sks, dosen, warna) in matkul) {
    id.add(
      await d.insert('mata_kuliah', {
        'nama': nama,
        'kode': kode,
        'sks': sks,
        'dosen': dosen,
        'warna': warna,
      }),
    );
  }

  for (final (m, judul, desk, tgl, prio, status) in [
    (
      3,
      'Membuat UI/UX Flutter',
      'Implementasi desain UI, navigasi, CRUD, dan database SQLite minimal 4 tabel.',
      waktu(1, 23, 59),
      'Sedang',
      'Sedang Dikerjakan',
    ),
    (
      0,
      'Project Toko Fashion dengan Laravel',
      'Bangun fitur akun, kategori, pembayaran, dan katalog produk.',
      waktu(3, 23, 59),
      'Tinggi',
      'Sedang Dikerjakan',
    ),
    (
      5,
      'Praproses dan Normalisasi Data',
      'Bersihkan data kosong dan normalisasi fitur dataset pelanggan.',
      waktu(0, 18),
      'Tinggi',
      'Belum Selesai',
    ),
    (
      7,
      'Laporan Praktikum Deploy VM',
      'Deploy aplikasi web ke virtual machine cloud beserta screenshot konfigurasi.',
      waktu(-1, 23, 59),
      'Sedang',
      'Belum Selesai',
    ),
    (
      1,
      'Dasar Smart Contract',
      'Tulis smart contract sederhana dan jelaskan biaya transaksinya.',
      waktu(-3, 23, 59),
      'Rendah',
      'Selesai',
    ),
    (
      6,
      'Esai Kode Etik Profesi TI',
      'Esai 2 halaman tentang tanggung jawab dan privasi pengguna.',
      waktu(5, 23, 59),
      'Rendah',
      'Belum Selesai',
    ),
    (
      4,
      'Proposal Bisnis Koskar',
      'Susun proposal bisnis kos khusus Karawang beserta analisis pasar.',
      waktu(7, 23, 59),
      'Tinggi',
      'Sedang Dikerjakan',
    ),
    (
      2,
      'Resume Dampak Teknologi',
      'Rangkum dampak teknologi terhadap masyarakat dari tiga jurnal.',
      waktu(2, 12),
      'Sedang',
      'Belum Selesai',
    ),
    (
      5,
      'Klasifikasi dengan Naive Bayes',
      'Latih dan evaluasi model Naive Bayes pada dataset yang diberikan.',
      waktu(-5, 23, 59),
      'Sedang',
      'Selesai',
    ),
    (
      3,
      'Implementasi CRUD SQLite',
      'Tambahkan CRUD dan relasi antar tabel pada aplikasi mobile.',
      waktu(4, 23, 59),
      'Tinggi',
      'Belum Selesai',
    ),
  ]) {
    await d.insert('tugas', {
      'matkul_id': id[m],
      'judul': judul,
      'deskripsi': desk,
      'deadline': tgl,
      'prioritas': prio,
      'status': status,
    });
  }

  for (final (m, hari, mulai, selesai, ruang) in [
    (3, 'Senin', '07:30', '10:00', 'Lab Lanjut 1'),
    (5, 'Senin', '10:30', '13:00', 'Lab Lanjut 2'),
    (6, 'Senin', '14:00', '15:40', 'Fasilkom 4.78-4'),
    (0, 'Selasa', '08:00', '10:30', 'Lab Komputer 3'),
    (1, 'Selasa', '13:00', '15:30', 'Lab Lanjut 2'),
    (7, 'Rabu', '09:00', '11:30', 'Lab Jaringan 1'),
    (2, 'Rabu', '13:00', '14:40', 'Ruang Teori 4.2'),
    (4, 'Kamis', '10:00', '11:40', 'Ruang Teori 3.1'),
    (3, 'Kamis', '13:00', '15:30', 'Lab Lanjut 1'),
    (0, 'Jumat', '08:00', '10:30', 'Lab Komputer 3'),
  ]) {
    await d.insert('jadwal', {
      'matkul_id': id[m],
      'hari': hari,
      'jam_mulai': mulai,
      'jam_selesai': selesai,
      'ruangan': ruang,
    });
  }

  for (final (m, judul, isi, lalu) in [
    (
      3,
      'Navigasi Flutter',
      'Rute antarhalaman dan cara kirim data dengan Navigator.push dan pop.',
      1,
    ),
    (
      5,
      'Praproses Data',
      'Tangani data kosong dan normalisasi fitur sebelum modeling.',
      3,
    ),
    (
      6,
      'Kode Etik Profesi',
      'Prinsip tanggung jawab dan privasi pengguna dalam profesi TI.',
      5,
    ),
    (
      1,
      'Dasar Smart Contract',
      'Fungsi kontrak pintar dan biaya transaksi (gas).',
      7,
    ),
    (
      3,
      'State Management',
      'setState untuk state lokal, Provider untuk state yang dibagi antar widget.',
      9,
    ),
    (
      0,
      'Routing Laravel',
      'Route::resource menghasilkan 7 rute CRUD, controller dibuat lewat artisan.',
      11,
    ),
    (
      7,
      'Model Layanan Cloud',
      'IaaS, PaaS, dan SaaS berbeda pada pembagian tanggung jawab penyedia dan pengguna.',
      13,
    ),
  ]) {
    await d.insert('catatan', {
      'matkul_id': id[m],
      'judul': judul,
      'isi': isi,
      'tanggal': waktu(-lalu, 9),
    });
  }
}
