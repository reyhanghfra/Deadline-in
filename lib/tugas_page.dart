import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'database_helper.dart';
import 'helpers.dart';
import 'models.dart';

const _indigo = Color(0xFF4F46E5);
const _merah = Color(0xFFDC2626);
const statusList = ['Belum Selesai', 'Sedang Dikerjakan', 'Selesai'];
const _prioritas = ['Rendah', 'Sedang', 'Tinggi'];
const _warnaStatus = {
  'Belum Selesai': Color(0xFF6B7280),
  'Sedang Dikerjakan': Color(0xFF2563EB),
  'Selesai': Color(0xFF16A34A),
  'Terlambat': _merah,
};
const _warnaPrio = {
  'Rendah': Color(0xFF15803D),
  'Sedang': Color(0xFFB45309),
  'Tinggi': Color(0xFFB91C1C),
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

  Future<void> _centang(Tugas t, bool selesai) async {
    await (await DB.db).update(
      'tugas',
      {'status': selesai ? 'Selesai' : 'Belum Selesai'},
      where: 'id = ?',
      whereArgs: [t.id],
    );
    _load();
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
      appBar: AppBar(title: const Text('Tugas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _buka(TugasForm(mk: _mk.values.toList())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: [
                const Text(
                  'Filter Mata Kuliah',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  '${_data.where((t) => t.status != 'Selesai').length} Tugas Aktif',
                  style: const TextStyle(color: _indigo, fontSize: 12),
                ),
              ],
            ),
          ),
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
                      showCheckmark: false,
                      selectedColor: _indigo,
                      labelStyle: TextStyle(
                        color: _status == s ? Colors.white : null,
                      ),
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
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final t = list[i];
                      final m = _mk[t.matkulId]!;
                      final s = t.statusTampil;
                      final selesai = s == 'Selesai';
                      final terlambat = s == 'Terlambat';
                      return Card(
                        color: selesai ? const Color(0xFFEEF2FF) : null,
                        shape: terlambat
                            ? RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: _merah.withValues(alpha: .5),
                                ),
                              )
                            : null,
                        child: InkWell(
                          onTap: () => _buka(TugasDetail(t: t, mk: _mk)),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 8, 12, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: selesai,
                                  onChanged: (v) => _centang(t, v!),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 10),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              t.judul,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                decoration: selesai
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          tag(s, _warnaStatus[s]!),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          tag(m.nama, Color(m.warna)),
                                          tag(
                                            t.prioritas,
                                            _warnaPrio[t.prioritas]!,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: 14,
                                            color: terlambat
                                                ? _merah
                                                : Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            sisaWaktu(t.deadline),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: terlambat ? _merah : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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
}

class TugasDetail extends StatelessWidget {
  final Tugas t;
  final Map<int, MataKuliah> mk;
  const TugasDetail({super.key, required this.t, required this.mk});

  @override
  Widget build(BuildContext context) {
    final m = mk[t.matkulId]!;
    final s = t.statusTampil;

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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      tag(
                        m.nama,
                        Color(m.warna),
                        ikon: Icons.menu_book_outlined,
                      ),
                      tag(s, _warnaStatus[s]!, ikon: Icons.schedule),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t.judul,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final (ikon, k, v) in [
                    (
                      Icons.calendar_today_outlined,
                      'Deadline',
                      '${tglJam(t.deadline)} WIB',
                    ),
                    (Icons.timer_outlined, 'Sisa waktu', sisaWaktu(t.deadline)),
                    (Icons.flag_outlined, 'Prioritas', t.prioritas),
                    (Icons.person_outline, 'Dosen', m.dosen),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(ikon, size: 18, color: _indigo),
                          const SizedBox(width: 10),
                          SizedBox(width: 90, child: Text(k)),
                          Expanded(
                            child: Text(
                              v,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: k == 'Sisa waktu'
                                    ? (s == 'Terlambat'
                                          ? _merah
                                          : const Color(0xFFD97706))
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Text(t.deskripsi.isEmpty ? '-' : t.deskripsi),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: t.status == 'Selesai'
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                  ),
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

  Future<void> _hapus() async {
    if (!await konfirmasiHapus(context)) return;
    await (await DB.db).delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [widget.t!.id],
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.t != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            isian(
              'Judul Tugas',
              TextFormField(
                controller: _judul,
                maxLength: 100,
                decoration: const InputDecoration(
                  hintText: 'Masukkan judul tugas...',
                  helperText: 'Maksimal 100 karakter',
                  counterText: '',
                ),
                validator: wajib,
              ),
            ),
            isian(
              'Mata Kuliah',
              DropdownButtonFormField<int>(
                initialValue: _mkId,
                isExpanded: true,
                hint: Text(
                  widget.mk.isEmpty
                      ? 'Tambah mata kuliah dulu di menu Matkul'
                      : 'Pilih mata kuliah...',
                ),
                items: [
                  for (final m in widget.mk)
                    DropdownMenuItem(value: m.id!, child: Text(m.nama)),
                ],
                onChanged: (v) => _mkId = v,
                validator: (v) => v == null ? 'Pilih mata kuliah' : null,
              ),
            ),
            isian(
              'Deskripsi',
              TextFormField(
                controller: _desk,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Catatan atau detail tugas...',
                ),
              ),
            ),
            isian(
              'Tanggal Deadline',
              InkWell(
                onTap: _pilihTgl,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_tgl)),
                ),
              ),
            ),
            isian(
              'Jam Deadline',
              InkWell(
                onTap: _pilihJam,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(DateFormat('HH:mm').format(_tgl)),
                ),
              ),
            ),
            isian(
              'Prioritas',
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: _indigo,
                    selectedForegroundColor: Colors.white,
                  ),
                  segments: [
                    for (final p in _prioritas)
                      ButtonSegment(value: p, label: Text(p)),
                  ],
                  selected: {_prio},
                  onSelectionChanged: (s) => setState(() => _prio = s.first),
                ),
              ),
            ),
            isian(
              'Status',
              DropdownButtonFormField<String>(
                initialValue: _status,
                items: [
                  for (final s in statusList)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => _status = v!,
              ),
            ),
            if (edit)
              TextButton.icon(
                onPressed: _hapus,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Tugas'),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _simpan,
              child: Text(edit ? 'Simpan Perubahan' : 'Simpan Tugas'),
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
