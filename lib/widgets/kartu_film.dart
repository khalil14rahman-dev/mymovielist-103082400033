// Widget kartu item film dengan tombol Edit (ModalBottomSheet), tombol Delete (konfirmasi),
// serta gesture UTS: tap ke detail, long-press ke edit page, dan double-tap untuk hapus.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/pages/film_detail_page.dart';
import 'package:mymovielist_103082400033/pages/film_edit_page.dart';
import 'package:mymovielist_103082400033/widgets/form_film_sheet.dart';
import 'package:mymovielist_103082400033/widgets/poster_image.dart';

class KartuFilm extends StatelessWidget {
  final Film film;

  const KartuFilm({super.key, required this.film});

  void _konfirmasiHapus(BuildContext context) {
    final controller = Get.find<FilmController>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Film'),
          content: Text('Hapus film "${film.judul}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('BATAL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                controller.hapusFilm(film.id);
              },
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );
  }

  void _bukaEditSheet(BuildContext context) {
    final controller = Get.find<FilmController>();
    FormFilmSheet.tampilkan(
      context,
      controller: controller,
      filmAwal: film,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Get.to(() => FilmDetailPage(filmId: film.id));
        },
        onLongPress: () {
          Get.to(() => FilmEditPage(film: film));
        },
        onDoubleTap: () => _konfirmasiHapus(context),
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 12, right: 4, top: 2, bottom: 2),
          leading: PosterImage(
            posterPath: film.posterPath,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(8),
            iconSize: 26,
          ),
          title: Text(
            film.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${film.genre} • Rating: ${film.rating.toStringAsFixed(1)}/10',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Edit Film',
                icon: const Icon(Icons.edit_outlined, size: 20),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
                onPressed: () => _bukaEditSheet(context),
              ),
              IconButton(
                tooltip: 'Hapus Film',
                icon: Icon(Icons.delete_outline, size: 20, color: Colors.red.shade600),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
                onPressed: () => _konfirmasiHapus(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
