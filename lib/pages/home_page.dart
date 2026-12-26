// Halaman utama dengan BottomNavigationBar dan IndexedStack agar state tab tidak hilang.

import 'package:flutter/material.dart';
import 'package:mymovielist_103082400033/pages/beranda_page.dart';
import 'package:mymovielist_103082400033/pages/film_list_page.dart';
import 'package:mymovielist_103082400033/pages/nobar_page.dart';
import 'package:mymovielist_103082400033/pages/rekomendasi_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    BerandaPage(),
    FilmListPage(),
    RekomendasiPage(),
    NobarPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Film'),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Rekomendasi',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.groups), label: 'Nobar'),
        ],
      ),
    );
  }
}
