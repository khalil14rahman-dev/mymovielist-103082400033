// Halaman detail film yang menampilkan informasi lengkap dan akses kamera poster.

import 'package:flutter/material.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      body: Center(child: Text('Detail Film ID: $filmId')),
    );
  }
}
