// Widget kartu item film pada tab Daftar Film dengan navigasi tap ke detail dan long-press ke edit.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/pages/film_detail_page.dart';
import 'package:mymovielist_103082400033/pages/film_edit_page.dart';
import 'package:mymovielist_103082400033/widgets/poster_image.dart';

class KartuFilm extends StatelessWidget {
  final Film film;

  const KartuFilm({super.key, required this.film});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: PosterImage(
          posterPath: film.posterPath,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.circular(8),
          iconSize: 28,
        ),
        title: Text(
          film.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${film.genre} • Rating: ${film.rating.toStringAsFixed(1)}/10',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Get.to(() => FilmDetailPage(filmId: film.id));
        },
        onLongPress: () {
          Get.to(() => FilmEditPage(film: film));
        },
      ),
    );
  }
}