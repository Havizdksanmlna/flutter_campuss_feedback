// lib/main.dart
// Entry point aplikasi Flutter Campus Feedback
// Dibuat oleh: [Nama Anda] - [NIM Anda]
// Mata Kuliah: Pemrograman Perangkat Bergerak
// Dosen: Ahmad Nasukha, S.Hum., M.S.I

import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Campus Feedback',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}