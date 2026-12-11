import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'database_helper.dart';
import 'helpers.dart';
import 'models.dart';

const statusList = ['Belum Selesai', 'Sedang Dikerjakan', 'Selesai'];
const _prioritas = ['Rendah', 'Sedang', 'Tinggi'];
const _warnaStatus = {
  'Belum Selesai': Colors.grey,
  'Sedang Dikerjakan': Colors.blue,
  'Selesai': Colors.green,
  'Terlambat': Colors.red,
};

class TugasPage extends StatefulWidget {
  const TugasPage({super.key});

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  List<Tugas> _data = [];
  Map<int, MataKuliah> _mk = {};
  String _status = 'Semua';
  int? _filterMk;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await DB.db;
    final t = await d.query('tugas', orderBy: 'deadline');
    final m = await d.query('mata_kuliah', orderBy: 'nama');
    if (!mounted) return;
    setState(() {
      _data = t.map(Tugas.fromMap).toList();
      _mk = {for (final r in m) r['id'] as int: MataKuliah.fromMap(r)};
    });
  }

  Future<void> _buka(Widget w) async {
    if (await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => w),
        ) ==
        true) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _data
        .where(
          (t) =>
              (_status == 'Semua' || t.statusTampil == _status) &&
              (_filterMk == null || t.matkulId == _filterMk),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas'),
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _buka(TugasForm(mk: _mk.values.toList())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<int?>(
              initialValue: _filterMk,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Semua Matkul'),
                ),
                for (final m in _mk.values)
                  DropdownMenuItem(value: m.id, child: Text(m.nama)),
              ],
              onChanged: (v) => setState(() => _filterMk = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (final s in ['Semua', ...statusList, 'Terlambat'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Tidak ada tugas'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final t = list[i];
                      final s = t.statusTampil;
                      return Card(
                        child: ListTile(
                          onTap: () => _buka(TugasDetail(t: t, mk: _mk)),
                          title: Text(t.judul),
                          subtitle: Text(
                            '${_mk[t.matkulId]!.nama} · ${t.prioritas}\n${sisaWaktu(t.deadline)}',
                          ),
                          isThreeLine: true,
                          trailing: Text(
                            s,
                            style: TextStyle(
                              color: _warnaStatus[s],
                              fontWeight: FontWeight.bold,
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
}

class TugasDetail extends StatelessWidget {
  final Tugas t;
  final Map<int, MataKuliah> mk;
  const TugasDetail({super.key, required this.t, required this.mk});

  @override
  Widget build(BuildContext context) {
    final m = mk[t.matkulId]!;

    Future<void> edit() async {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => TugasForm(mk: mk.values.toList(), t: t),
        ),
      );
      if (ok == true && context.mounted) Navigator.pop(context, true);
    }

    Future<void> hapus() async {
      if (!await konfirmasiHapus(context)) return;
      await (await DB.db).delete('tugas', where: 'id = ?', whereArgs: [t.id]);
      if (context.mounted) Navigator.pop(context, true);
    }

    Future<void> selesai() async {
      await (await DB.db).update(
        'tugas',
        {'status': 'Selesai'},
        where: 'id = ?',
        whereArgs: [t.id],
      );
      if (context.mounted) Navigator.pop(context, true);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(onPressed: edit, icon: const Icon(Icons.edit_outlined)),
          IconButton(onPressed: hapus, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.judul, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final r in {
            'Mata Kuliah': m.nama,
            'Status': t.statusTampil,
            'Deadline': '${tglJam(t.deadline)} WIB',
            'Sisa waktu': sisaWaktu(t.deadline),
            'Prioritas': t.prioritas,
            'Dosen': m.dosen,
          }.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 110, child: Text(r.key)),
                  Expanded(
                    child: Text(
                      r.value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Deskripsi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(t.deskripsi.isEmpty ? '-' : t.deskripsi),
        ],
      ),
      bottomNavigationBar: t.status == 'Selesai'
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: selesai,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Tandai Selesai'),
                ),
              ),
            ),
    );
  }
}

class TugasForm extends StatefulWidget {
  final Tugas? t;
  final List<MataKuliah> mk;
  const TugasForm({super.key, required this.mk, this.t});

  @override
  State<TugasForm> createState() => _TugasFormState();
}

class _TugasFormState extends State<TugasForm> {
  final _key = GlobalKey<FormState>();
  late final _judul = TextEditingController(text: widget.t?.judul);
  late final _desk = TextEditingController(text: widget.t?.deskripsi);
  late int? _mkId = widget.t?.matkulId;
  late DateTime _tgl =
      widget.t?.deadline ?? DateTime.now().add(const Duration(days: 1));
  late String _prio = widget.t?.prioritas ?? 'Sedang';
  late String _status = widget.t?.status ?? statusList[0];

  Future<void> _pilihTgl() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tgl,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null)
      setState(
        () => _tgl = DateTime(d.year, d.month, d.day, _tgl.hour, _tgl.minute),
      );
  }

  Future<void> _pilihJam() async {
    final j = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_tgl),
    );
    if (j != null)
      setState(
        () =>
            _tgl = DateTime(_tgl.year, _tgl.month, _tgl.day, j.hour, j.minute),
      );
  }

  Future<void> _simpan() async {
    if (!_key.currentState!.validate()) return;
    final t = Tugas(
      id: widget.t?.id,
      matkulId: _mkId!,
      judul: _judul.text.trim(),
      deskripsi: _desk.text.trim(),
      deadline: _tgl,
      prioritas: _prio,
      status: _status,
    );
    final d = await DB.db;
    if (widget.t == null) {
      await d.insert('tugas', t.toMap());
    } else {
      await d.update('tugas', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.t == null ? 'Tambah Tugas' : 'Edit Tugas'),
    ),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _judul,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Judul Tugas'),
            validator: wajib,
          ),
          DropdownButtonFormField<int>(
            initialValue: _mkId,
            decoration: const InputDecoration(labelText: 'Mata Kuliah'),
            hint: Text(
              widget.mk.isEmpty
                  ? 'Tambah mata kuliah dulu di menu Matkul'
                  : 'Pilih mata kuliah',
            ),
            items: [
              for (final m in widget.mk)
                DropdownMenuItem(value: m.id!, child: Text(m.nama)),
            ],
            onChanged: (v) => _mkId = v,
            validator: (v) => v == null ? 'Pilih mata kuliah' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desk,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Deskripsi'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pilihTgl,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(DateFormat('dd MMM yyyy', 'id_ID').format(_tgl)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pilihJam,
                  icon: const Icon(Icons.access_time),
                  label: Text(DateFormat('HH:mm').format(_tgl)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Prioritas'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              for (final p in _prioritas)
                ButtonSegment(value: p, label: Text(p)),
            ],
            selected: {_prio},
            onSelectionChanged: (s) => setState(() => _prio = s.first),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              for (final s in statusList)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => _status = v!,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _simpan, child: const Text('Simpan Tugas')),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    ),
  );
}
