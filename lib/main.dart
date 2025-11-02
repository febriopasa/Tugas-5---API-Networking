import 'package:flutter/material.dart';
import '/screens/country_list_screen.dart';

// Menjalankan widget utama bernama MyApp
void main() => runApp(const MyApp());

// Mengatur tema dan halaman awal
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static const String _title = 'Daftar Negara API';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _title,
      theme: ThemeData(primarySwatch: Colors.blue),
      // Halaman pertama yang ditampilkan
      home: const CountryListScreen(),
    );
  }
}
