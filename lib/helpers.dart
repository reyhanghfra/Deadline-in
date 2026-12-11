import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String? wajib(String? v) =>
    v == null || v.trim().isEmpty ? 'Wajib diisi' : null;

String tglJam(DateTime d) =>
    DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(d);

String sisaWaktu(DateTime d) {
  final n = DateTime.now();
  final h = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  final j = DateFormat('HH:mm').format(d);
  return switch (h) {
    0 => 'Hari ini, $j',
    1 => 'Besok, $j',
    -1 => 'Kemarin, $j',
    > 1 => '$h hari lagi',
    _ => '${-h} hari lalu',
  };
}

Future<bool> konfirmasiHapus(
  BuildContext context, [
  String pesan = 'Data yang dihapus tidak dapat dikembalikan.',
]) async =>
    await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Hapus data ini?'),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ??
    false;
