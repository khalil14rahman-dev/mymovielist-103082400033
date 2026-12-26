// Model data rekomendasi film eksternal yang diambil dari REST API mockapi.io.

class RekomendasiFilm {
  final String id;
  final String judul;
  final String genre;
  final int tahunRilis;
  final double ratingRekomendasi;
  final String pengusul;
  final String sinopsis;

  RekomendasiFilm({
    required this.id,
    required this.judul,
    required this.genre,
    required this.tahunRilis,
    required this.ratingRekomendasi,
    required this.pengusul,
    required this.sinopsis,
  });

  factory RekomendasiFilm.fromJson(Map<String, dynamic> json) {
    final rawTahun = json['tahunRilis'];
    final int tahun = rawTahun is num
        ? rawTahun.toInt()
        : int.tryParse(rawTahun?.toString() ?? '') ?? 2025;

    final rawRating = json['ratingRekomendasi'];
    final double rating = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse(rawRating?.toString() ?? '') ?? 0.0;

    return RekomendasiFilm(
      id: (json['id'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      genre: (json['genre'] ?? 'Drama').toString(),
      tahunRilis: tahun,
      ratingRekomendasi: rating.clamp(0.0, 10.0),
      pengusul: (json['pengusul'] ?? '-').toString(),
      sinopsis: (json['sinopsis'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'genre': genre,
      'tahunRilis': tahunRilis.toString(),
      'ratingRekomendasi': ratingRekomendasi,
      'pengusul': pengusul,
      'sinopsis': sinopsis,
    };
  }
}
