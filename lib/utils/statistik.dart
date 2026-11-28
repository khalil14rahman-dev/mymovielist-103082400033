// Kumpulan fungsi utilitas statistik untuk mengolah daftar Film.

import 'package:mymovielist_103082400033/models/film.dart';

/// Menghitung rata-rata rating film; mengembalikan 0.0 jika list kosong,
/// dan membulatkan hasil ke 2 angka desimal.
double hitungRataRating(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 0.0;
  }

  final totalRating = daftarFilm.fold<double>(
    0.0,
    (sum, film) => sum + film.rating,
  );
  final rataRata = totalRating / daftarFilm.length;
  return double.parse(rataRata.toStringAsFixed(2));
}

/// Mengembalikan nama genre yang paling banyak muncul menggunakan Map,
/// atau "Belum ada" jika list kosong.
String genreTerbanyak(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 'Belum ada';
  }

  final Map<String, int> frekuensiGenre = {};
  for (final film in daftarFilm) {
    frekuensiGenre[film.genre] = (frekuensiGenre[film.genre] ?? 0) + 1;
  }

  String genreTeratas = '';
  int jumlahTerbanyak = -1;

  frekuensiGenre.forEach((genre, jumlah) {
    if (jumlah > jumlahTerbanyak) {
      jumlahTerbanyak = jumlah;
      genreTeratas = genre;
    }
  });

  return genreTeratas;
}

/// Menyaring film dengan rating >= minRating menggunakan `.where()`
/// dan mengurutkannya secara descending berdasarkan rating.
List<Film> filterFavorit(List<Film> daftarFilm, double minRating) {
  final hasilFilter = daftarFilm
      .where((film) => film.rating >= minRating)
      .toList();

  hasilFilter.sort((a, b) => b.rating.compareTo(a.rating));
  return hasilFilter;
}
