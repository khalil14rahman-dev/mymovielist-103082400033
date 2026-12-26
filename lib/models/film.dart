// Model data utama untuk merepresentasikan entitas Film pada aplikasi MyMovieList.

class Film {
  String id;
  String judul;
  String genre; // Action, Drama, Comedy, Horror, Sci-Fi
  double rating; // Rentang 0.0 - 10.0
  DateTime tglTonton;
  String catatan;
  String? posterPath;
  String? lokasiAlamat;
  double? lokasiLat;
  double? lokasiLng;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
    this.lokasiAlamat,
    this.lokasiLat,
    this.lokasiLng,
  });

  Film copyWith({
    String? id,
    String? judul,
    String? genre,
    double? rating,
    DateTime? tglTonton,
    String? catatan,
    String? posterPath,
    String? lokasiAlamat,
    double? lokasiLat,
    double? lokasiLng,
  }) {
    return Film(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      tglTonton: tglTonton ?? this.tglTonton,
      catatan: catatan ?? this.catatan,
      posterPath: posterPath ?? this.posterPath,
      lokasiAlamat: lokasiAlamat ?? this.lokasiAlamat,
      lokasiLat: lokasiLat ?? this.lokasiLat,
      lokasiLng: lokasiLng ?? this.lokasiLng,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'genre': genre,
      'rating': rating,
      'tgl_tonton': tglTonton.toIso8601String(),
      'catatan': catatan,
      'poster_path': posterPath,
      'lokasi_alamat': lokasiAlamat,
      'lokasi_lat': lokasiLat,
      'lokasi_lng': lokasiLng,
    };
  }

  factory Film.fromMap(Map<String, dynamic> map) {
    return Film(
      id: map['id'] as String,
      judul: map['judul'] as String,
      genre: map['genre'] as String,
      rating: (map['rating'] as num).toDouble(),
      tglTonton: DateTime.parse(map['tgl_tonton'] as String),
      catatan: (map['catatan'] as String?) ?? '',
      posterPath: map['poster_path'] as String?,
      lokasiAlamat: map['lokasi_alamat'] as String?,
      lokasiLat: (map['lokasi_lat'] as num?)?.toDouble(),
      lokasiLng: (map['lokasi_lng'] as num?)?.toDouble(),
    );
  }
}
