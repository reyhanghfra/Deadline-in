import 'package:flutter/material.dart';

// SEMENTARA: data mata kuliah masih dari file Jadwal.
// Nanti diganti dengan data tabel `mata_kuliah` milik Reyhan.
import '../jadwal/jadwal_data.dart';
import 'catatan_data.dart';

/// Form untuk menulis catatan baru, atau mengedit jika [awal] diisi.
/// Mengembalikan [CatatanItem] lewat Navigator.pop saat disimpan.
class FormCatatanScreen extends StatefulWidget {
  final CatatanItem? awal;
  final int? matkulAwal;

  const FormCatatanScreen({super.key, this.awal, this.matkulAwal});

  @override
  State<FormCatatanScreen> createState() => _FormCatatanScreenState();
}

class _FormCatatanScreenState extends State<FormCatatanScreen> {
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _latar = Color(0xFFF8F9FC);

  final _kunci = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _isi = TextEditingController();
  int? _matkulId;

  bool get _mengedit => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.awal;
    if (awal != null) {
      _judul.text = awal.judul;
      _isi.text = awal.isi;
      _matkulId = awal.matkulId;
    } else {
      _matkulId = widget.matkulAwal;
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  InputDecoration _dekorasi(String label, {String? hint}) {
    final garis = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      filled: true,
      fillColor: Colors.white,
      border: garis,
      enabledBorder: garis,
      focusedBorder: garis.copyWith(
        borderSide: const BorderSide(color: _indigo, width: 1.6),
      ),
    );
  }

  void _simpan() {
    if (!_kunci.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      CatatanItem(
        id: widget.awal?.id,
        matkulId: _matkulId!,
        judul: _judul.text.trim(),
        isi: _isi.text.trim(),
        // Saat mengedit, tanggal pembuatan tidak berubah.
        tanggal: widget.awal?.tanggal ?? tanggalHariIniIso(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        title: Text(
          _mengedit ? 'Edit Catatan' : 'Tambah Catatan',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _kunci,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judul,
              maxLength: 100,
              textInputAction: TextInputAction.next,
              decoration: _dekorasi('Judul', hint: 'Masukkan judul catatan'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul wajib diisi'
                  : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _matkulId,
              isExpanded: true,
              decoration: _dekorasi('Mata Kuliah'),
              hint: const Text('Pilih mata kuliah'),
              items: [
                for (final m in matkulContoh)
                  DropdownMenuItem(value: m.id, child: Text(m.nama)),
              ],
              onChanged: (nilai) => setState(() => _matkulId = nilai),
              validator: (v) => v == null ? 'Mata kuliah wajib dipilih' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _isi,
              minLines: 8,
              maxLines: 16,
              keyboardType: TextInputType.multiline,
              decoration: _dekorasi(
                'Isi Catatan',
                hint: 'Tulis ringkasan materi atau catatan penting di sini...',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Isi catatan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _simpan,
                child: Text(
                  _mengedit ? 'Simpan Perubahan' : 'Simpan Catatan',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
