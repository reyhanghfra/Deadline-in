import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const palet = [
  0xFF4F46E5,
  0xFFF97316,
  0xFF22C55E,
  0xFFB45309,
  0xFFEF4444,
  0xFF3B82F6,
];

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

Widget tag(String teks, Color c, {IconData? ikon}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  decoration: BoxDecoration(
    color: c.withValues(alpha: .15),
    borderRadius: BorderRadius.circular(6),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (ikon != null) ...[
        Icon(ikon, size: 12, color: c),
        const SizedBox(width: 4),
      ],
      Flexible(
        child: Text(
          teks,
          style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  ),
);

Widget isian(String label, Widget child) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      child,
    ],
  ),
);

Future<bool> konfirmasiHapus(
  BuildContext context, [
  String pesan = 'Data yang dihapus tidak dapat dikembalikan.',
]) async =>
    await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        icon: const CircleAvatar(
          backgroundColor: Color(0xFFFEE2E2),
          child: Icon(Icons.delete_outline, color: Color(0xFFB91C1C)),
        ),
        title: const Text('Hapus data ini?', textAlign: TextAlign.center),
        content: Text(pesan, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    ) ??
    false;
