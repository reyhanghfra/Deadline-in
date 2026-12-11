class MataKuliah {
  final int? id;
  final String nama, kode, dosen;
  final int sks, warna;
  MataKuliah({
    this.id,
    required this.nama,
    required this.kode,
    required this.dosen,
    required this.sks,
    required this.warna,
  });

  factory MataKuliah.fromMap(Map<String, Object?> m) => MataKuliah(
    id: m['id'] as int,
    nama: m['nama'] as String,
    kode: m['kode'] as String,
    dosen: m['dosen'] as String,
    sks: m['sks'] as int,
    warna: m['warna'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nama': nama,
    'kode': kode,
    'dosen': dosen,
    'sks': sks,
    'warna': warna,
  };
}

class Tugas {
  final int? id;
  final int matkulId;
  final String judul, deskripsi, prioritas, status;
  final DateTime deadline;
  Tugas({
    this.id,
    required this.matkulId,
    required this.judul,
    required this.deskripsi,
    required this.deadline,
    required this.prioritas,
    required this.status,
  });

  // "Terlambat" dihitung otomatis, tidak disimpan di database
  String get statusTampil =>
      status != 'Selesai' && deadline.isBefore(DateTime.now())
      ? 'Terlambat'
      : status;

  factory Tugas.fromMap(Map<String, Object?> m) => Tugas(
    id: m['id'] as int,
    matkulId: m['matkul_id'] as int,
    judul: m['judul'] as String,
    deskripsi: m['deskripsi'] as String,
    deadline: DateTime.parse(m['deadline'] as String),
    prioritas: m['prioritas'] as String,
    status: m['status'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'matkul_id': matkulId,
    'judul': judul,
    'deskripsi': deskripsi,
    'deadline': deadline.toIso8601String(),
    'prioritas': prioritas,
    'status': status,
  };
}

class Jadwal {
  final int? id;
  final int matkulId;
  final String hari, jamMulai, jamSelesai, ruangan;
  Jadwal({
    this.id,
    required this.matkulId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruangan,
  });

  factory Jadwal.fromMap(Map<String, Object?> m) => Jadwal(
    id: m['id'] as int,
    matkulId: m['matkul_id'] as int,
    hari: m['hari'] as String,
    jamMulai: m['jam_mulai'] as String,
    jamSelesai: m['jam_selesai'] as String,
    ruangan: m['ruangan'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'matkul_id': matkulId,
    'hari': hari,
    'jam_mulai': jamMulai,
    'jam_selesai': jamSelesai,
    'ruangan': ruangan,
  };
}

class Catatan {
  final int? id;
  final int matkulId;
  final String judul, isi;
  final DateTime tanggal;
  Catatan({
    this.id,
    required this.matkulId,
    required this.judul,
    required this.isi,
    required this.tanggal,
  });

  factory Catatan.fromMap(Map<String, Object?> m) => Catatan(
    id: m['id'] as int,
    matkulId: m['matkul_id'] as int,
    judul: m['judul'] as String,
    isi: m['isi'] as String,
    tanggal: DateTime.parse(m['tanggal'] as String),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'matkul_id': matkulId,
    'judul': judul,
    'isi': isi,
    'tanggal': tanggal.toIso8601String(),
  };
}
