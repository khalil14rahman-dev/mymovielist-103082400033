// Controller GetX utama untuk mengelola state daftar film (sinkron SQLite), filter genre, dan notifikasi.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/helpers/database_helper.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/utils/statistik.dart';

class FilmController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final RxList<Film> daftarFilm = <Film>[].obs;
  final RxString filterGenre = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    muatDariDatabase();
  }

  Future<void> muatDariDatabase() async {
    try {
      isLoading.value = true;
      final data = await _dbHelper.readItem();
      daftarFilm.assignAll(data);
    } catch (e) {
      tampilkanErrorDatabase('Gagal memuat data film: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Mengembalikan daftar film yang sudah disesuaikan dengan [filterGenre].
  List<Film> get filmTersaring {
    if (filterGenre.value.isEmpty) {
      return daftarFilm.toList();
    }
    return daftarFilm.where((film) => film.genre == filterGenre.value).toList();
  }

  /// Mengembalikan maksimal 3 film terbaru untuk ditampilkan di Beranda.
  List<Film> get filmTerbaru {
    final salinan = daftarFilm.toList()
      ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return salinan.take(3).toList();
  }

  double get rataRating => hitungRataRating(daftarFilm.toList());

  String get genreTeratas => genreTerbanyak(daftarFilm.toList());

  Future<void> tambahFilm(Film film) async {
    try {
      await _dbHelper.addItem(film);
      final data = await _dbHelper.readItem();
      daftarFilm.assignAll(data);
      Get.snackbar(
        'Berhasil',
        'Film "${film.judul}" ditambahkan ke daftar.',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      tampilkanErrorDatabase('Gagal menambah film: $e');
    }
  }

  Future<void> updateFilm(Film filmDiperbarui) async {
    try {
      final index = daftarFilm.indexWhere((item) => item.id == filmDiperbarui.id);
      if (index == -1) return;

      await _dbHelper.updateItem(filmDiperbarui);
      final data = await _dbHelper.readItem();
      daftarFilm.assignAll(data);
      Get.snackbar(
        'Diperbarui',
        'Data film "${filmDiperbarui.judul}" berhasil diperbarui.',
        backgroundColor: Colors.blue.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      tampilkanErrorDatabase('Gagal memperbarui film: $e');
    }
  }

  Future<void> hapusFilm(String id) async {
    try {
      final index = daftarFilm.indexWhere((item) => item.id == id);
      if (index == -1) return;

      final judulDihapus = daftarFilm[index].judul;
      await _dbHelper.deleteItem(id);
      daftarFilm.removeAt(index);
      Get.snackbar(
        'Dihapus',
        'Film "$judulDihapus" telah dihapus.',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      tampilkanErrorDatabase('Gagal menghapus film: $e');
    }
  }

  Future<void> setPosterPath(String id, String path) async {
    try {
      final index = daftarFilm.indexWhere((item) => item.id == id);
      if (index == -1) return;

      final filmBaru = daftarFilm[index].copyWith(posterPath: path);
      await _dbHelper.updateItem(filmBaru);
      daftarFilm[index] = filmBaru;
      daftarFilm.refresh();
      Get.snackbar(
        'Poster Tersimpan',
        'Poster untuk "${filmBaru.judul}" berhasil diperbarui.',
        backgroundColor: Colors.teal.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      tampilkanErrorDatabase('Gagal menyimpan poster: $e');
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

  void tampilkanErrorDatabase(String pesan) {
    Get.snackbar(
      'Kesalahan Penyimpanan',
      pesan,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
