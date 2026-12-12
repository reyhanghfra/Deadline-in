import 'package:flutter/material.dart';

import '../../helpers.dart';
import '../../models.dart';
import '../matkul_cache.dart';
import 'form_jadwal_screen.dart';
import 'jadwal_data.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _garis = Color(0xFFE5E7EB);
  static const Color _merah = Color(0xFFDC2626);
  static const List<String> _singkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

  late final DateTime _senin;
  late int _indeks;

  @override
  void initState() {
    super.initState();
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    if (sekarang.weekday == DateTime.sunday) {
      // Hari Minggu tidak ada kuliah: tampilkan minggu depan mulai Senin.
      _senin = hariIni.add(const Duration(days: 1));
      _indeks = 0;
    } else {
      _senin = hariIni.subtract(Duration(days: sekarang.weekday - 1));
      _indeks = sekarang.weekday - 1;
    }
    JadwalStore.instance.muat();
  }

  DateTime get _tanggalDipilih => _senin.add(Duration(days: _indeks));

  bool _sedangBerlangsung(Jadwal j) {
    final sekarang = DateTime.now();
    final tanggal = _tanggalDipilih;
    final hariIni = tanggal.year == sekarang.year &&
        tanggal.month == sekarang.month &&
        tanggal.day == sekarang.day;
    if (!hariIni) {
      return false;
    }
    final menit = sekarang.hour * 60 + sekarang.minute;
    return menit >= j.menitMulai && menit < j.menitSelesai;
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _tambah() async {
    if (MatkulCache.semua.isEmpty) {
      _pesan('Tambahkan mata kuliah dulu di menu Matkul');
      return;
    }
    final hasil = await Navigator.of(context).push<Jadwal>(
      MaterialPageRoute(
        builder: (_) => FormJadwalScreen(hariAwal: daftarHari[_indeks]),
      ),
    );
    if (hasil == null || !mounted) {
      return;
    }
    await JadwalStore.instance.tambah(hasil);
    if (!mounted) {
      return;
    }
    setState(() => _indeks = daftarHari.indexOf(hasil.hari));
    _pesan('Jadwal disimpan');
  }

  Future<void> _ubah(Jadwal item) async {
    final hasil = await Navigator.of(context).push<Jadwal>(
      MaterialPageRoute(builder: (_) => FormJadwalScreen(awal: item)),
    );
    if (hasil == null || !mounted) {
      return;
    }
    await JadwalStore.instance.ubah(hasil);
    if (!mounted) {
      return;
    }
    setState(() => _indeks = daftarHari.indexOf(hasil.hari));
    _pesan('Perubahan disimpan');
  }

  Future<void> _hapus(Jadwal item) async {
    final yakin = await konfirmasiHapus(context);
    if (!yakin || !mounted) {
      return;
    }
    await JadwalStore.instance.hapus(item.id!);
    if (!mounted) {
      return;
    }
    _pesan('Jadwal dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: const Text(
          'Jadwal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
        backgroundColor: _indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: JadwalStore.instance,
        builder: (context, _) {
          if (!JadwalStore.instance.dimuat) {
            return const Center(child: CircularProgressIndicator());
          }
          final hari = daftarHari[_indeks];
          final daftar = JadwalStore.instance.untukHari(hari);
          return Column(
            children: [
              _pemilihHari(),
              _judulHari(hari, daftar.length),
              Expanded(
                child: daftar.isEmpty
                    ? _kosong()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: daftar.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _baris(daftar[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pemilihHari() {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: daftarHari.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final tanggal = _senin.add(Duration(days: i));
          final aktif = i == _indeks;
          return GestureDetector(
            onTap: () => setState(() => _indeks = i),
            child: Container(
              width: 54,
              decoration: BoxDecoration(
                color: aktif ? _indigo : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: aktif ? _indigo : _garis),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _singkat[i],
                    style: TextStyle(
                      fontSize: 12,
                      color: aktif ? Colors.white70 : const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tanggal.day}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: aktif ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _judulHari(String hari, int jumlah) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$hari, ${formatTanggal(_tanggalDipilih)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              '$jumlah jadwal kuliah',
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosong() {
    final belumAdaMatkul = MatkulCache.semua.isEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              belumAdaMatkul
                  ? Icons.menu_book_outlined
                  : Icons.event_available_outlined,
              size: 48,
              color: _indigo,
            ),
            const SizedBox(height: 12),
            Text(
              belumAdaMatkul
                  ? 'Belum ada mata kuliah'
                  : 'Tidak ada kelas hari ini',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              belumAdaMatkul
                  ? 'Tambahkan mata kuliah di menu Matkul, lalu kembali ke sini '
                      'untuk menyusun jadwal.'
                  : 'Gunakan waktu luang untuk belajar mandiri atau '
                      'beristirahat. Ketuk tombol + untuk menambah jadwal.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(Jadwal j) {
    final matkul = MatkulCache.cari(j.matkulId);
    final warna = warnaMatkul(matkul);
    final berlangsung = _sedangBerlangsung(j);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.jamMulai,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  j.jamSelesai,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: _garis),
            ),
            child: InkWell(
              onTap: () => _ubah(j),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(width: 5, color: warna),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    matkul?.nama ?? 'Mata kuliah',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (berlangsung) _lencanaBerlangsung(),
                                _menu(j),
                              ],
                            ),
                            Text(
                              matkul?.dosen ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    j.ruangan,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _lencanaBerlangsung() {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Berlangsung',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF16A34A),
        ),
      ),
    );
  }

  Widget _menu(Jadwal j) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, size: 20),
      padding: EdgeInsets.zero,
      onSelected: (pilihan) {
        if (pilihan == 'edit') {
          _ubah(j);
        } else {
          _hapus(j);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(
          value: 'hapus',
          child: Text('Hapus', style: TextStyle(color: _merah)),
        ),
      ],
    );
  }
}
