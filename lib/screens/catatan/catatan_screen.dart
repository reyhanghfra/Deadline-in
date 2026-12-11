import 'package:flutter/material.dart';

// SEMENTARA: data mata kuliah masih dari file Jadwal.
// Nanti diganti dengan data tabel `mata_kuliah` milik Reyhan.
import '../jadwal/jadwal_data.dart';
import 'catatan_data.dart';
import 'form_catatan_screen.dart';

const List<String> _bulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// "2026-12-07" -> "7 Des 2026".
String _tanggalSingkat(String iso) {
  final bagian = iso.split('-');
  final bulan = int.parse(bagian[1]);
  return '${int.parse(bagian[2])} ${_bulanSingkat[bulan - 1]} ${bagian[0]}';
}

class CatatanScreen extends StatefulWidget {
  const CatatanScreen({super.key});

  @override
  State<CatatanScreen> createState() => _CatatanScreenState();
}

class _CatatanScreenState extends State<CatatanScreen> {
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _latar = Color(0xFFF8F9FC);
  static const Color _garis = Color(0xFFE5E7EB);
  static const Color _merah = Color(0xFFDC2626);

  final _cari = TextEditingController();
  int? _filterId; // null = semua mata kuliah
  String _kata = '';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.of(context).push<CatatanItem>(
      MaterialPageRoute(
        builder: (_) => FormCatatanScreen(matkulAwal: _filterId),
      ),
    );
    if (hasil == null || !mounted) {
      return;
    }
    CatatanStore.instance.tambah(hasil);
    // Pastikan catatan baru langsung terlihat.
    _cari.clear();
    setState(() {
      _kata = '';
      if (_filterId != null) {
        _filterId = hasil.matkulId;
      }
    });
    _pesan('Catatan disimpan');
  }

  Future<void> _ubah(CatatanItem item) async {
    final hasil = await Navigator.of(context).push<CatatanItem>(
      MaterialPageRoute(builder: (_) => FormCatatanScreen(awal: item)),
    );
    if (hasil == null || !mounted) {
      return;
    }
    CatatanStore.instance.ubah(hasil);
    _cari.clear();
    setState(() {
      _kata = '';
      if (_filterId != null) {
        _filterId = hasil.matkulId;
      }
    });
    _pesan('Perubahan disimpan');
  }

  Future<void> _hapus(CatatanItem item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: _merah, size: 32),
        title: const Text('Hapus data ini?'),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _merah),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) {
      return;
    }
    CatatanStore.instance.hapus(item.id!);
    _pesan('Catatan dihapus');
  }

  /// Terapkan filter mata kuliah dan kata pencarian pada kelompok catatan.
  List<KelompokCatatan> _saring(List<KelompokCatatan> semua) {
    final kata = _kata.trim().toLowerCase();
    final hasil = <KelompokCatatan>[];
    for (final k in semua) {
      if (_filterId != null && k.matkulId != _filterId) {
        continue;
      }
      final daftar = k.catatan.where((c) {
        return kata.isEmpty ||
            c.judul.toLowerCase().contains(kata) ||
            c.isi.toLowerCase().contains(kata);
      }).toList();
      if (daftar.isNotEmpty) {
        hasil.add(KelompokCatatan(k.matkulId, daftar));
      }
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Catatan',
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
        listenable: CatatanStore.instance,
        builder: (context, _) {
          final semua = CatatanStore.instance.kelompok();
          final tampil = _saring(semua);
          return Column(
            children: [
              _kolomCari(),
              _filterMatkul(),
              Expanded(
                child: tampil.isEmpty
                    ? _kosong(adaData: semua.isNotEmpty)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        children: [
                          for (final k in tampil) ..._kelompok(k),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kolomCari() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextField(
        controller: _cari,
        onChanged: (nilai) => setState(() => _kata = nilai),
        decoration: InputDecoration(
          hintText: 'Cari catatan',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _kata.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _cari.clear();
                    setState(() => _kata = '');
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _garis),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _garis),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _indigo, width: 1.6),
          ),
        ),
      ),
    );
  }

  Widget _filterMatkul() {
    Widget chip(String label, int? id) {
      final aktif = _filterId == id;
      return ChoiceChip(
        label: Text(label),
        selected: aktif,
        showCheckmark: false,
        selectedColor: _indigo,
        backgroundColor: Colors.white,
        side: BorderSide(color: aktif ? _indigo : _garis),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: aktif ? Colors.white : const Color(0xFF374151),
        ),
        onSelected: (_) => setState(() => _filterId = id),
      );
    }

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          chip('Semua', null),
          for (final m in matkulContoh) ...[
            const SizedBox(width: 8),
            chip(m.nama, m.id),
          ],
        ],
      ),
    );
  }

  Widget _kosong({required bool adaData}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.edit_note, size: 48, color: _indigo),
            const SizedBox(height: 12),
            Text(
              adaData ? 'Tidak ada catatan yang cocok' : 'Belum ada catatan',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              adaData
                  ? 'Coba kata kunci lain atau pilih mata kuliah yang berbeda.'
                  : 'Ketuk tombol + untuk menulis catatan pertama.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  /// Satu kelompok: judul mata kuliah, lalu kartu catatan dalam dua kolom.
  List<Widget> _kelompok(KelompokCatatan k) {
    final matkul = cariMatkul(k.matkulId);
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: matkul.warna,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                matkul.nama,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${k.catatan.length} catatan',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
      LayoutBuilder(
        builder: (context, batas) {
          final lebar = (batas.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final c in k.catatan)
                SizedBox(width: lebar, child: _kartu(c, matkul)),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
    ];
  }

  Widget _kartu(CatatanItem c, MatkulOpsi matkul) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: matkul.warna.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: matkul.warna.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        onTap: () => _ubah(c),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 6, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  c.judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  c.isi,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tanggalSingkat(c.tanggal),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  _menu(c),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(CatatanItem c) {
    return PopupMenuButton<String>(
      onSelected: (pilihan) {
        if (pilihan == 'edit') {
          _ubah(c);
        } else {
          _hapus(c);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(
          value: 'hapus',
          child: Text('Hapus', style: TextStyle(color: _merah)),
        ),
      ],
      child: const Padding(
        padding: EdgeInsets.all(6),
        child: Icon(Icons.more_horiz, size: 18, color: Color(0xFF6B7280)),
      ),
    );
  }
}
