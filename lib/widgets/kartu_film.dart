// Widget kartu item film dengan dukungan gesture onTap, onLongPress, dan onDoubleTap.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/pages/film_detail_page.dart';
import 'package:mymovielist_103082400033/pages/film_edit_page.dart';

class KartuFilm extends StatelessWidget {
  final Film film;

  const KartuFilm({super.key, required this.film});

  void _konfirmasiHapus(BuildContext context, FilmController controller) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Hapus film ${film.judul}?'),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
            ElevatedButton(
              onPressed: () {
                controller.hapusFilm(film.id);
                Get.back();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();

    return InkWell(
      onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
      onLongPress: () => Get.to(() => FilmEditPage(film: film)),
      onDoubleTap: () => _konfirmasiHapus(context, c),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ListTile(
          leading: SizedBox(
            width: 52,
            height: 72,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: film.posterPath != null && film.posterPath!.isNotEmpty
                  ? Image.file(
                      File(film.posterPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: Colors.indigo.shade100,
                        child: const Icon(Icons.movie, color: Colors.indigo),
                      ),
                    )
                  : Container(
                      color: Colors.indigo.shade100,
                      child: const Icon(Icons.movie, color: Colors.indigo),
                    ),
            ),
          ),
          title: Text(
            film.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${film.genre} • Rating: ${film.rating.toStringAsFixed(1)}/10',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
