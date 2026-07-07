import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/absen_masuk_screen.dart';
import 'screens/absen_keluar_screen.dart';
import 'screens/riwayat_screen.dart';

void main() {
  runApp(const AbsensiApp());
}

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Absensi",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      initialRoute: "/",

      routes: {
        "/": (context) => const LoginScreen(),
        "/home": (context) => const HomeScreen(),
        "/profile": (context) => const ProfileScreen(),
        "/masuk": (context) => const AbsenMasukScreen(),
        "/keluar": (context) => const AbsenKeluarScreen(),
        "/riwayat": (context) => const RiwayatScreen(),
      },
    );
  }
}