// Halaman detail film dengan poster/placeholder, chip genre berwarna, rating bintang, tanggal, lokasi, catatan, dan FAB kamera.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/pages/kamera_page.dart';
import 'package:mymovielist_103082400033/widgets/poster_image.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  Color _warnaGenre(String genre) {
    switch (genre) {
      case 'Action':
        return Colors.deepOrange;
      case 'Drama':
        return Colors.indigo;
      case 'Comedy':
        return Colors.teal;
      case 'Horror':
        return Colors.red.shade700;
      case 'Sci-Fi':
        return Colors.purple;
      default:
        return Colors.blueGrey;
    }
  }

  Widget _bangunBintangRating(double rating) {
    final filledStars = (rating / 2).round().clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(
          5,
          (index) => Icon(
            index < filledStars ? Icons.star : Icons.star_border,
            color: Colors.amber.shade700,
            size: 22,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${rating.toStringAsFixed(1)} / 10.0',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  String _formatTanggal(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d-$m-${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();

    return Obx(() {
      final Film? film = c.daftarFilm.firstWhereOrNull(
        (item) => item.id == filmId,
      );
      if (film == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Film')),
          body: const Center(child: Text('Data film tidak ditemukan.')),
        );
      }

      final chipColor = _warnaGenre(film.genre);
      final adaAlamat =
          film.lokasiAlamat != null && film.lokasiAlamat!.trim().isNotEmpty;
      final adaKoordinat = film.lokasiLat != null && film.lokasiLng != null;

      return Scaffold(
        appBar: AppBar(title: const Text('Detail Film')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterImage(
                posterPath: film.posterPath,
                width: double.infinity,
                height: 260,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(16),
                iconSize: 64,
              ),
              const SizedBox(height: 16),
              Text(
                film.judul,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Chip(
                label: Text(
                  film.genre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: chipColor,
              ),
              const SizedBox(height: 12),
              _bangunBintangRating(film.rating),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Tanggal Tonton: ${_formatTanggal(film.tglTonton)}',
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: Colors.teal.shade700,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Lokasi Tonton',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (adaAlamat || adaKoordinat) ...[
                          if (adaAlamat)
                            Text(
                              film.lokasiAlamat!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          if (adaKoordinat) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Koordinat: ${film.lokasiLat!.toStringAsFixed(6)}, ${film.lokasiLng!.toStringAsFixed(6)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.teal.shade800,
                              ),
                            ),
                          ],
                        ] else
                          const Text(
                            'Belum ada lokasi tersimpan. Pilih titik bioskop lewat tab Lokasi.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Catatan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          film.catatan.isEmpty
                              ? 'Tidak ada catatan.'
                              : film.catatan,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Get.to(() => KameraFilmPage(filmId: film.id));
          },
          icon: const Icon(Icons.camera_alt),
          label: const Text('Kamera Poster'),
        ),
      );
    });
  }
}
