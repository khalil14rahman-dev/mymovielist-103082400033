// Halaman detail film menampilkan poster/placeholder, judul besar, chip genre, rating bintang, tanggal, dan catatan.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/pages/kamera_page.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  Color _warnaGenre(String genre) {
    switch (genre) {
      case 'Action':
        return Colors.red.shade600;
      case 'Drama':
        return Colors.indigo.shade600;
      case 'Comedy':
        return Colors.amber.shade800;
      case 'Horror':
        return Colors.deepPurple.shade700;
      case 'Sci-Fi':
        return Colors.teal.shade700;
      default:
        return Colors.blueGrey.shade700;
    }
  }

  Widget _buildBintangRating(double rating) {
    final jumlahBintangPenuh = (rating / 2).round().clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(
          5,
          (index) => Icon(
            index < jumlahBintangPenuh ? Icons.star : Icons.star_border,
            color: Colors.amber.shade700,
            size: 20,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${rating.toStringAsFixed(1)} / 10.0',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      body: Obx(() {
        final Film? film = c.daftarFilm.firstWhereOrNull(
          (item) => item.id == filmId,
        );

        if (film == null) {
          return const Center(child: Text('Data film tidak ditemukan.'));
        }

        final tanggalFormatted =
            '${film.tglTonton.day.toString().padLeft(2, '0')}-${film.tglTonton.month.toString().padLeft(2, '0')}-${film.tglTonton.year}';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 240,
                  width: double.infinity,
                  child: film.posterPath != null && film.posterPath!.isNotEmpty
                      ? Image.file(
                          File(film.posterPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: Colors.indigo.shade100,
                            child: const Center(
                              child: Icon(
                                Icons.movie,
                                size: 64,
                                color: Colors.indigo,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.indigo.shade100,
                          child: const Center(
                            child: Icon(
                              Icons.movie,
                              size: 64,
                              color: Colors.indigo,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                film.judul,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Chip(
                label: Text(
                  film.genre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: _warnaGenre(film.genre),
              ),
              const SizedBox(height: 12),
              _buildBintangRating(film.rating),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Tanggal Tonton: $tanggalFormatted',
                    style: const TextStyle(color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Catatan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        film.catatan.isEmpty
                            ? 'Tidak ada catatan.'
                            : film.catatan,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 72),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => KameraFilmPage(filmId: filmId)),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Kamera Poster'),
      ),
    );
  }
}
