import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'matkul_page.dart';
import 'tugas_page.dart';
import 'screens/beranda/beranda_screen.dart';
import 'screens/catatan/catatan_screen.dart';
import 'screens/jadwal/jadwal_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Deadline.in',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF4F46E5),
      scaffoldBackgroundColor: const Color(0xFFF5F3FF),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
    ),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _i = 0;

    static const _pages = <Widget>[
    BerandaScreen(),
    TugasPage(),
    JadwalScreen(),
    CatatanScreen(),
    MatkulPage(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _pages[_i],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _i,
      onDestinationSelected: (i) => setState(() => _i = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        NavigationDestination(icon: Icon(Icons.checklist), label: 'Tugas'),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Jadwal',
        ),
        NavigationDestination(
          icon: Icon(Icons.description_outlined),
          label: 'Catatan',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Matkul',
        ),
      ],
    ),
  );
}
