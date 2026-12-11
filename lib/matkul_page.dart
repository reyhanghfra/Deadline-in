import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'helpers.dart';
import 'models.dart';

const palet = [
  0xFF4F46E5,
  0xFFF97316,
  0xFF22C55E,
  0xFFB45309,
  0xFFEF4444,
  0xFF3B82F6,
];

class MatkulPage extends StatefulWidget {
  const MatkulPage({super.key});

  @override
  State<MatkulPage> createState() => _MatkulPageState();
}

class _MatkulPageState extends State<MatkulPage> {
  List<MataKuliah> _data = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await (await DB.db).query('mata_kuliah', orderBy: 'nama');
    if (!mounted) return;
    setState(() => _data = rows.map(MataKuliah.fromMap).toList());
  }

  Future<void> _buka([MataKuliah? m]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MatkulForm(m: m)),
    );
    if (ok == true) _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mata Kuliah'),
      backgroundColor: Colors.transparent,
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _buka,
      child: const Icon(Icons.add),
    ),
    body: _data.isEmpty
        ? const Center(child: Text('Belum ada mata kuliah'))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _data.length,
            itemBuilder: (_, i) {
              final m = _data[i];
              return Card(
                child: ListTile(
                  onTap: () => _buka(m),
                  leading: CircleAvatar(
                    backgroundColor: Color(m.warna),
                    child: Text(
                      m.nama
                          .trim()
                          .split(RegExp(r'\s+'))
                          .take(2)
                          .map((w) => w[0])
                          .join()
                          .toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(m.nama),
                  subtitle: Text('${m.kode} · ${m.sks} SKS\n${m.dosen}'),
                  isThreeLine: true,
                ),
              );
            },
          ),
  );
}

class MatkulForm extends StatefulWidget {
  final MataKuliah? m;
  const MatkulForm({super.key, this.m});

  @override
  State<MatkulForm> createState() => _MatkulFormState();
}

class _MatkulFormState extends State<MatkulForm> {
  final _key = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.m?.nama);
  late final _kode = TextEditingController(text: widget.m?.kode);
  late final _dosen = TextEditingController(text: widget.m?.dosen);
  late int _sks = widget.m?.sks ?? 3;
  late int _warna = widget.m?.warna ?? palet[0];

  Future<void> _simpan() async {
    if (!_key.currentState!.validate()) return;
    final m = MataKuliah(
      id: widget.m?.id,
      nama: _nama.text.trim(),
      kode: _kode.text.trim(),
      dosen: _dosen.text.trim(),
      sks: _sks,
      warna: _warna,
    );
    final d = await DB.db;
    if (widget.m == null) {
      await d.insert('mata_kuliah', m.toMap());
    } else {
      await d.update(
        'mata_kuliah',
        m.toMap(),
        where: 'id = ?',
        whereArgs: [m.id],
      );
    }
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _hapus() async {
    if (!await konfirmasiHapus(
      context,
      'Semua tugas, jadwal, dan catatan mata kuliah ini juga akan terhapus.',
    )) {
      return;
    }
    await (await DB.db).delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [widget.m!.id],
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.m == null ? 'Tambah Mata Kuliah' : 'Edit Mata Kuliah'),
    ),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama Mata Kuliah'),
            validator: wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _kode,
            decoration: const InputDecoration(labelText: 'Kode'),
            validator: wajib,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('SKS'),
              const Spacer(),
              IconButton(
                onPressed: _sks > 1 ? () => setState(() => _sks--) : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$_sks'),
              IconButton(
                onPressed: _sks < 6 ? () => setState(() => _sks++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          TextFormField(
            controller: _dosen,
            decoration: const InputDecoration(labelText: 'Dosen Pengampu'),
            validator: wajib,
          ),
          const SizedBox(height: 16),
          const Text('Pilih Warna'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              for (final c in palet)
                GestureDetector(
                  onTap: () => setState(() => _warna = c),
                  child: CircleAvatar(
                    backgroundColor: Color(c),
                    child: _warna == c
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _simpan,
            child: const Text('Simpan Mata Kuliah'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          if (widget.m != null)
            TextButton(
              onPressed: _hapus,
              child: const Text(
                'Hapus Mata Kuliah',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    ),
  );
}
