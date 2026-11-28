// Halaman edit data film dengan form pre-filled dan aksi perbarui atau batal.

import 'package:flutter/material.dart';
import 'package:mymovielist_103082400033/models/film.dart';

class FilmEditPage extends StatelessWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: Center(child: Text('Edit Film: ${film.judul}')),
    );
  }
}
