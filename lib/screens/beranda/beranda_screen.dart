import 'package:flutter/material.dart';

import '../../database_helper.dart';
import '../../helpers.dart';
import '../../models.dart';
import '../../tugas_page.dart';
import '../jadwal/jadwal_data.dart';
import '../matkul_cache.dart';

/// Nama yang tampil pada sapaan di bagian atas Beranda.
const String _namaPengguna = 'Mahasiswa';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _garis = Color(0xFFE5E7EB);
  static const Color _abu = Color(0xFF6B7280);
  static const Color _hijau = Color(0xFF16A34A);
  static const Color _kuning = Color(0xFFD97706);
  static const Color _merah = Color(0xFFDC2626);
  static const Color _biru = Color(0xFF2563EB);

  bool _memuat = true;
  List<Tugas> _tugas = [];
  List<Jadwal> _jadwal = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final d = await DB.db;
    await MatkulCache.muat();
    final tugas = (await d.query('tugas')).map(Tugas.fromMap).toList();
    final jadwal = (await d.query('jadwal')).map(Jadwal.fromMap).toList();
    if (!mounted) {
      return;
    }
    setState(() {
      _tugas = tugas;
      _jadwal = jadwal;
      _memuat = false;
    });
  }

  // ---- Perhitungan data ----------------------------------------------------

  /// Tugas yang belum selesai (termasuk yang terlambat).
  List<Tugas> get _aktif => _tugas.where((t) => t.status != 'Selesai').toList();

  int get _jumlahSelesai => _tugas.where((t) => t.status == 'Selesai').length;

  /// Tugas aktif yang deadline-nya jatuh dalam 7 hari ke depan.
  int get _deadlineMingguIni {
    final sekarang = DateTime.now();
    final batas = sekarang.add(const Duration(days: 7));
    return _aktif
        .where(
          (t) => !t.deadline.isBefore(sekarang) && t.deadline.isBefore(batas),
        )
        .length;
  }

  /// Tiga tugas aktif dengan deadline paling dekat (yang terlambat di atas).
  List<Tugas> get _terdekat {
    final daftar = _aktif;
    daftar.sort((a, b) => a.deadline.compareTo(b.deadline));
    return daftar.take(3).toList();
  }

  /// Kelas hari ini. Jika hari ini tidak ada kelas (atau semua sudah selesai),
  /// tampilkan kelas pada hari kuliah berikutnya.
  ({String hari, bool hariIni, List<Jadwal> kelas})? _kelasTampil() {
    final sekarang = DateTime.now();
    final menit = sekarang.hour * 60 + sekarang.minute;
    for (var i = 0; i < 8; i++) {
      final tanggal = sekarang.add(Duration(days: i));
      if (tanggal.weekday == DateTime.sunday) {
        continue;
      }
      final hari = daftarHari[tanggal.weekday - 1];
      final daftar = _jadwal.where((j) => j.hari == hari).toList();
      daftar.sort((a, b) => a.menitMulai.compareTo(b.menitMulai));
      if (daftar.isEmpty) {
        continue;
      }
      if (i == 0 && daftar.every((j) => menit >= j.menitSelesai)) {
        continue;
      }
      return (hari: hari, hariIni: i == 0, kelas: daftar);
    }
    return null;
  }

  // ---- Tampilan ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _memuat
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _muat,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _sapaan(),
                    const SizedBox(height: 16),
                    _ringkasan(),
                    ..._bagianKelas(),
                    ..._bagianDeadline(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _sapaan() {
    final sekarang = DateTime.now();
    final namaHari = sekarang.weekday == DateTime.sunday
        ? 'Minggu'
        : daftarHari[sekarang.weekday - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Halo, $_namaPengguna 👋',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          '$namaHari, ${formatTanggal(sekarang)}',
          style: const TextStyle(fontSize: 13, color: _abu),
        ),
      ],
    );
  }

  Widget _ringkasan() {
    return Row(
      children: [
        Expanded(
          child: _kartuAngka(
            'Tugas Aktif',
            _aktif.length,
            Icons.assignment_outlined,
            _indigo,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _kartuAngka(
            'Deadline Minggu Ini',
            _deadlineMingguIni,
            Icons.timer_outlined,
            _kuning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _kartuAngka(
            'Selesai',
            _jumlahSelesai,
            Icons.check_circle_outline,
            _hijau,
          ),
        ),
      ],
    );
  }

  Widget _kartuAngka(String label, int angka, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: 18, color: warna),
          ),
          const SizedBox(height: 10),
          Text(
            '$angka',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            maxLines: 2,
            style: const TextStyle(fontSize: 11.5, color: _abu),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(String teks, {String? samping}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          if (samping != null)
            Text(samping, style: const TextStyle(fontSize: 13, color: _abu)),
        ],
      ),
    );
  }

  Widget _kotakKosong(IconData ikon, String teks) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 32, color: _indigo),
          const SizedBox(height: 8),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: _abu),
          ),
        ],
      ),
    );
  }

  // ---- Kelas ---------------------------------------------------------------

  List<Widget> _bagianKelas() {
    final tampil = _kelasTampil();
    if (tampil == null) {
      return [
        _judulBagian('Kelas Hari Ini'),
        _kotakKosong(
          Icons.event_available_outlined,
          'Belum ada jadwal kuliah. Tambahkan di menu Jadwal.',
        ),
      ];
    }
    return [
      _judulBagian(
        tampil.hariIni ? 'Kelas Hari Ini' : 'Kelas Berikutnya',
        samping: tampil.hariIni ? null : tampil.hari,
      ),
      SizedBox(
        height: 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tampil.kelas.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _kartuKelas(tampil.kelas[i], tampil.hariIni),
        ),
      ),
    ];
  }

  Widget _kartuKelas(Jadwal j, bool hariIni) {
    final matkul = MatkulCache.cari(j.matkulId);
    final warna = warnaMatkul(matkul);
    final sekarang = DateTime.now();
    final menit = sekarang.hour * 60 + sekarang.minute;

    String? label;
    Color warnaLabel = _abu;
    if (hariIni) {
      if (menit >= j.menitSelesai) {
        label = 'Selesai';
      } else if (menit >= j.menitMulai) {
        label = 'Berlangsung';
        warnaLabel = _hijau;
      } else {
        label = 'Akan Datang';
        warnaLabel = _indigo;
      }
    }

    return Container(
      width: 250,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 5, color: warna),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${j.jamMulai} - ${j.jamSelesai}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _indigo,
                          ),
                        ),
                      ),
                      if (label != null)
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: warnaLabel,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    matkul?.nama ?? 'Mata kuliah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: _abu,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          j.ruangan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dosen: ${matkul?.dosen ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: _abu),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Deadline ------------------------------------------------------------

  List<Widget> _bagianDeadline() {
    final daftar = _terdekat;
    return [
      _judulBagian('Deadline Terdekat'),
      if (daftar.isEmpty)
        _kotakKosong(
          Icons.task_alt,
          _tugas.isEmpty
              ? 'Belum ada tugas. Tambahkan di menu Tugas.'
              : 'Semua tugas sudah selesai. Kerja bagus!',
        )
      else
        for (final t in daftar) ...[_kartuTugas(t), const SizedBox(height: 12)],
    ];
  }

  Color _warnaDeadline(Tugas t) {
    if (t.statusTampil == 'Terlambat') {
      return _merah;
    }
    final sisa = t.deadline.difference(DateTime.now());
    return sisa.inHours < 48 ? _kuning : _biru;
  }

  Future<void> _bukaDetail(Tugas t) async {
    final mk = {for (final m in MatkulCache.semua) m.id!: m};
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TugasDetail(t: t, mk: mk),
      ),
    );
    if (berubah == true) _muat();
  }

  Widget _kartuTugas(Tugas t) {
    final matkul = MatkulCache.cari(t.matkulId);
    final warnaMk = warnaMatkul(matkul);
    final warnaTenggat = _warnaDeadline(t);

    return GestureDetector(
      onTap: () => _bukaDetail(t),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _garis),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: warnaMk.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      matkul?.nama ?? 'Mata kuliah',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: warnaMk,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: warnaTenggat.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    sisaWaktu(t.deadline),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: warnaTenggat,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              t.judul,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            if (t.deskripsi.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                t.deskripsi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: _abu),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.flag_outlined, size: 15, color: warnaTenggat),
                const SizedBox(width: 4),
                Text(
                  '${t.statusTampil}  ·  Prioritas ${t.prioritas}',
                  style: const TextStyle(fontSize: 12, color: _abu),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
