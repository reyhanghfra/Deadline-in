import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'dummy_data.dart';

class DB {
  static Database? _db;

  static Future<Database> get db async => _db ??= await openDatabase(
    join(await getDatabasesPath(), 'deadline_in.db'),
    version: 1,
    onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
    onOpen: (d) async {
      if (Sqflite.firstIntValue(
            await d.rawQuery('SELECT COUNT(*) FROM mata_kuliah'),
          ) ==
          0) {
        await isiDataDummy(d);
      }
    },
    onCreate: (d, _) async {
      const fk =
          'matkul_id INTEGER NOT NULL REFERENCES mata_kuliah(id) ON DELETE CASCADE';
      await d.execute(
        'CREATE TABLE mata_kuliah(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT NOT NULL, kode TEXT NOT NULL, sks INTEGER NOT NULL, '
        'dosen TEXT NOT NULL, warna INTEGER NOT NULL)',
      );
      await d.execute(
        'CREATE TABLE tugas(id INTEGER PRIMARY KEY AUTOINCREMENT, $fk, '
        'judul TEXT NOT NULL, deskripsi TEXT NOT NULL, deadline TEXT NOT NULL, '
        'prioritas TEXT NOT NULL, status TEXT NOT NULL)',
      );
      await d.execute(
        'CREATE TABLE jadwal(id INTEGER PRIMARY KEY AUTOINCREMENT, $fk, '
        'hari TEXT NOT NULL, jam_mulai TEXT NOT NULL, jam_selesai TEXT NOT NULL, '
        'ruangan TEXT NOT NULL)',
      );
      await d.execute(
        'CREATE TABLE catatan(id INTEGER PRIMARY KEY AUTOINCREMENT, $fk, '
        'judul TEXT NOT NULL, isi TEXT NOT NULL, tanggal TEXT NOT NULL)',
      );
    },
  );
}
