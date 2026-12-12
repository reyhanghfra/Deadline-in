import 'package:flutter/material.dart';

import '../../models.dart';
import '../matkul_cache.dart';
import 'jadwal_data.dart';

/// Form untuk menambah jadwal baru, atau mengedit jika [awal] diisi.
/// Mengembalikan [Jadwal] lewat Navigator.pop saat disimpan.
class FormJadwalScreen extends StatefulWidget {
  final Jadwal? awal;
  final String? hariAwal;

  const FormJadwalScreen({super.key, this.awal, this.hariAwal});

  @override
  State<FormJadwalScreen> createState() => _FormJadwalScreenState();
}

class _FormJadwalScreenState extends State<FormJadwalScreen> {
  static const Color _indigo = Color(0xFF4F46E5);

  final _kunci = GlobalKey<FormState>();
  final _ruangan = TextEditingController();
  final _jamMulai = TextEditingController();
  final _jamSelesai = TextEditingController();

  int? _matkulId;
  String? _hari;

  bool get _mengedit => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.awal;
    if (awal != null) {
      // Jika mata kuliahnya sudah tidak ada, biarkan kosong agar dipilih ulang.
      _matkulId = MatkulCache.cari(awal.matkulId) == null ? null : awal.matkulId;
      _hari = awal.hari;
      _ruangan.text = awal.ruangan;
      _jamMulai.text = awal.jamMulai;
      _jamSelesai.text = awal.jamSelesai;
    } else {
      _hari = widget.hariAwal;
    }
  }

  @override
  void dispose() {
    _ruangan.dispose();
    _jamMulai.dispose();
    _jamSelesai.dispose();
    super.dispose();
  }

  InputDecoration _dekorasi(String label, {String? hint, IconData? ikon}) {
    final garis = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: ikon == null ? null : Icon(ikon, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: garis,
      enabledBorder: garis,
      focusedBorder: garis.copyWith(
        borderSide: const BorderSide(color: _indigo, width: 1.6),
      ),
    );
  }

  Future<void> _pilihJam(TextEditingController kontrol) async {
    var awal = const TimeOfDay(hour: 8, minute: 0);
    if (kontrol.text.isNotEmpty) {
      final menit = jamKeMenit(kontrol.text);
      awal = TimeOfDay(hour: menit ~/ 60, minute: menit % 60);
    }
    final hasil = await showTimePicker(
      context: context,
      initialTime: awal,
      builder: (ctx, anak) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: anak!,
      ),
    );
    if (hasil == null || !mounted) {
      return;
    }
    setState(() => kontrol.text = formatJam(hasil));
  }

  void _simpan() {
    if (!_kunci.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      Jadwal(
        id: widget.awal?.id,
        matkulId: _matkulId!,
        hari: _hari!,
        jamMulai: _jamMulai.text,
        jamSelesai: _jamSelesai.text,
        ruangan: _ruangan.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matkul = _matkulId == null ? null : MatkulCache.cari(_matkulId!);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          _mengedit ? 'Edit Jadwal' : 'Tambah Jadwal',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _kunci,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _matkulId,
              isExpanded: true,
              decoration: _dekorasi('Mata Kuliah'),
              hint: const Text('Pilih mata kuliah'),
              items: [
                for (final m in MatkulCache.semua)
                  DropdownMenuItem(value: m.id!, child: Text(m.nama)),
              ],
              onChanged: (nilai) => setState(() => _matkulId = nilai),
              validator: (v) => v == null ? 'Mata kuliah wajib dipilih' : null,
            ),
            if (matkul != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Dosen: ${matkul.dosen}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _hari,
              isExpanded: true,
              decoration: _dekorasi('Hari'),
              hint: const Text('Pilih hari'),
              items: [
                for (final h in daftarHari)
                  DropdownMenuItem(value: h, child: Text(h)),
              ],
              onChanged: (nilai) => setState(() => _hari = nilai),
              validator: (v) => v == null ? 'Hari wajib dipilih' : null,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _jamMulai,
                    readOnly: true,
                    onTap: () => _pilihJam(_jamMulai),
                    decoration: _dekorasi(
                      'Jam Mulai',
                      hint: '--:--',
                      ikon: Icons.schedule,
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Jam mulai wajib diisi'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _jamSelesai,
                    readOnly: true,
                    onTap: () => _pilihJam(_jamSelesai),
                    decoration: _dekorasi(
                      'Jam Selesai',
                      hint: '--:--',
                      ikon: Icons.schedule,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Jam selesai wajib diisi';
                      }
                      if (_jamMulai.text.isNotEmpty &&
                          jamKeMenit(v) <= jamKeMenit(_jamMulai.text)) {
                        return 'Harus setelah jam mulai';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ruangan,
              textInputAction: TextInputAction.done,
              decoration: _dekorasi(
                'Ruangan',
                hint: 'Contoh: Lab Lanjut 1',
                ikon: Icons.location_on_outlined,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Ruangan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 28),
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
                  _mengedit ? 'Simpan Perubahan' : 'Simpan Jadwal',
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
