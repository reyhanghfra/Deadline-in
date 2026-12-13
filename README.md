# Deadline.in

Aplikasi pengelola tugas, jadwal kuliah, dan catatan mahasiswa (Flutter + SQLite offline).
Projek UAS Pemrograman Berbasis Mobile 2026/2027, projek baru (bukan lanjutan UTS).

## Anggota
- Reyhan Ghofar Anggoro (2410631170103)
- Octavian Sinar Ramadhan (2410631170043)

## Fitur
CRUD Tugas, Matkul, Jadwal, Catatan · database SQLite 4 tabel berelasi ·
sisa waktu dan status "Terlambat" otomatis · filter tugas · ringkasan Beranda.

## Cara menjalankan
Prasyarat: Flutter 3.41.9 (Dart ^3.13.5), emulator Android atau Chrome.

    flutter pub get
    flutter run              # Android
    flutter run -d chrome    # Web

Data contoh terisi otomatis saat aplikasi pertama kali dibuka.

## Struktur
lib/ (kode utama) · lib/screens/ (Beranda, Jadwal, Catatan) · database_helper.dart (4 tabel)