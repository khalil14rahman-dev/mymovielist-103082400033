// Unit test untuk memverifikasi fungsi statistik pada lib/utils/statistik.dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/utils/statistik.dart';

void main() {
  Film buatFilm({
    required String id,
    required String judul,
    required String genre,
    required double rating,
  }) {
    return Film(
      id: id,
      judul: judul,
      genre: genre,
      rating: rating,
      tglTonton: DateTime(2026, 11, 28),
      catatan: 'Catatan uji',
    );
  }

  group('Pengujian fungsi statistik.dart', () {
    test('1. hitungRataRating mengembalikan 0.0 jika list kosong', () {
      expect(hitungRataRating([]), 0.0);
    });

    test(
      '2. hitungRataRating menghitung rata-rata dan membulatkan 2 desimal',
      () {
        final films = [
          buatFilm(id: '1', judul: 'Film A', genre: 'Action', rating: 8.0),
          buatFilm(id: '2', judul: 'Film B', genre: 'Drama', rating: 7.5),
          buatFilm(id: '3', judul: 'Film C', genre: 'Sci-Fi', rating: 8.3),
        ];

        // (8.0 + 7.5 + 8.3) / 3 = 23.8 / 3 = 7.9333... -> 7.93
        expect(hitungRataRating(films), 7.93);
      },
    );

    test('3. genreTerbanyak mengembalikan "Belum ada" jika list kosong', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test(
      '4. genreTerbanyak mengembalikan genre dengan frekuensi tertinggi',
      () {
        final films = [
          buatFilm(id: '1', judul: 'Film 1', genre: 'Sci-Fi', rating: 9.0),
          buatFilm(id: '2', judul: 'Film 2', genre: 'Sci-Fi', rating: 8.5),
          buatFilm(id: '3', judul: 'Film 3', genre: 'Comedy', rating: 7.0),
          buatFilm(id: '4', judul: 'Film 4', genre: 'Drama', rating: 8.0),
        ];

        expect(genreTerbanyak(films), 'Sci-Fi');
      },
    );

    test(
      '5. filterFavorit menyaring rating >= minRating dan mengurutkan desc',
      () {
        final films = [
          buatFilm(id: '1', judul: 'Low', genre: 'Horror', rating: 6.5),
          buatFilm(id: '2', judul: 'Mid', genre: 'Drama', rating: 8.0),
          buatFilm(id: '3', judul: 'High', genre: 'Action', rating: 9.5),
          buatFilm(id: '4', judul: 'Edge', genre: 'Comedy', rating: 7.5),
        ];

        final favorit = filterFavorit(films, 7.5);

        expect(favorit.length, 3);
        expect(favorit.map((f) => f.judul).toList(), ['High', 'Mid', 'Edge']);
      },
    );
  });
}
