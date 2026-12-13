import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'helpers.dart';
import 'models.dart';

const _peringatan =
    'Semua tugas, jadwal, dan catatan mata kuliah ini juga akan terhapus.';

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

  Future<void> _hapus(MataKuliah m) async {
    if (!await konfirmasiHapus(context, _peringatan)) return;
    await (await DB.db).delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [m.id],
    );
    _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mata Kuliah')),
    floatingActionButton: FloatingActionButton(
      onPressed: _buka,
      child: const Icon(Icons.add),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Daftar Mata Kuliah',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: _data.isEmpty
              ? const Center(child: Text('Belum ada mata kuliah'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                  itemCount: _data.length,
                  itemBuilder: (_, i) {
                    final m = _data[i];
                    final c = Color(m.warna);
                    return Card(
                      child: InkWell(
                        onTap: () => _buka(m),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: c.withValues(alpha: .15),
                                child: Text(
                                  m.nama
                                      .trim()
                                      .split(RegExp(r'\s+'))
                                      .take(2)
                                      .map((w) => w[0])
                                      .join()
                                      .toUpperCase(),
                                  style: TextStyle(
                                    color: c,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            m.nama,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        tag('${m.sks} SKS', c),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m.kode,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.person_outline,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            m.dosen,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) =>
                                    v == 'edit' ? _buka(m) : _hapus(m),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'hapus',
                                    child: Text(
                                      'Hapus',
                                      style: TextStyle(
                                        color: Color(0xFFB91C1C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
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
    if (!await konfirmasiHapus(context, _peringatan)) return;
    await (await DB.db).delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [widget.m!.id],
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.m != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(edit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            isian(
              'Nama Mata Kuliah',
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  hintText: 'cth: Pemrograman Berorientasi Objek',
                ),
                validator: wajib,
              ),
            ),
            isian(
              'Kode',
              TextFormField(
                controller: _kode,
                decoration: const InputDecoration(hintText: 'cth: IF-403'),
                validator: wajib,
              ),
            ),
            isian(
              'SKS',
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Text('Jumlah SKS'),
                    const Spacer(),
                    IconButton(
                      onPressed: _sks > 1 ? () => setState(() => _sks--) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$_sks',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                    IconButton(
                      onPressed: _sks < 6 ? () => setState(() => _sks++) : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
            isian(
              'Dosen Pengampu',
              TextFormField(
                controller: _dosen,
                decoration: const InputDecoration(
                  hintText: 'cth: Dr. Ir. Rinaldi Munir, M.T.',
                ),
                validator: wajib,
              ),
            ),
            isian(
              'Pilih Warna',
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
            ),
            if (edit)
              TextButton.icon(
                onPressed: _hapus,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Mata Kuliah'),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _simpan,
              child: Text(edit ? 'Simpan Perubahan' : 'Simpan Mata Kuliah'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
