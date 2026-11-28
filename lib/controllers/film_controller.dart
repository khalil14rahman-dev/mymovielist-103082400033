// Controller GetX utama untuk mengelola state daftar film, filter genre, dan notifikasi.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/utils/statistik.dart';

class FilmController extends GetxController {
  final RxList<Film> daftarFilm = <Film>[].obs;
  final RxString filterGenre = ''.obs;

  /// Mengembalikan daftar film yang sudah disesuaikan dengan [filterGenre].
  List<Film> get filmTersaring {
    if (filterGenre.value.isEmpty) {
      return daftarFilm.toList();
    }
    return daftarFilm
        .where((film) => film.genre == filterGenre.value)
        .toList();
  }

  /// Mengembalikan maksimal 3 film terbaru untuk ditampilkan di Beranda.
  List<Film> get filmTerbaru {
    final salinan = daftarFilm.toList()
      ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return salinan.take(3).toList();
  }

  double get rataRating => hitungRataRating(daftarFilm.toList());

  String get genreTeratas => genreTerbanyak(daftarFilm.toList());

  void tambahFilm(Film film) {
    daftarFilm.add(film);
    Get.snackbar(
      'Berhasil',
      'Film "${film.judul}" ditambahkan ke daftar.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void updateFilm(Film filmDiperbarui) {
    final index = daftarFilm.indexWhere((item) => item.id == filmDiperbarui.id);
    if (index != -1) {
      daftarFilm[index] = filmDiperbarui;
      daftarFilm.refresh();
      Get.snackbar(
        'Diperbarui',
        'Data film "${filmDiperbarui.judul}" berhasil diperbarui.',
        backgroundColor: Colors.blue.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void hapusFilm(String id) {
    final index = daftarFilm.indexWhere((item) => item.id == id);
    if (index != -1) {
      final judulDihapus = daftarFilm[index].judul;
      daftarFilm.removeAt(index);
      Get.snackbar(
        'Dihapus',
        'Film "$judulDihapus" telah dihapus.',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void setPosterPath(String id, String path) {
    final index = daftarFilm.indexWhere((item) => item.id == id);
    if (index != -1) {
      daftarFilm[index].posterPath = path;
      daftarFilm.refresh();
      Get.snackbar(
        'Poster Tersimpan',
        'Poster untuk "${daftarFilm[index].judul}" berhasil diperbarui.',
        backgroundColor: Colors.teal.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void gantiFilter(String genre) {
    if (filterGenre.value == genre) {
      filterGenre.value = '';
    } else {
      filterGenre.value = genre;
    }
  }

  void tampilkanErrorValidasi(String pesan) {
    Get.snackbar(
      'Validasi Gagal',
      pesan,
      backgroundColor: Colors.orange.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}