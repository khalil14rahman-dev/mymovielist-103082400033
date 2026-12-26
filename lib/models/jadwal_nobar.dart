// Model data jadwal nonton bareng (kolaboratif) yang disimpan pada Cloud Firestore.

import 'package:cloud_firestore/cloud_firestore.dart';

typedef JsonMap = Map<String, dynamic>;

class JadwalNobar {
  final String id;
  final String judulFilm;
  final String penyelenggara;
  final DateTime tanggalNobar;
  final int maksPeserta;
  final String catatan;
  final String? lokasiAlamat;
  final double? lokasiLat;
  final double? lokasiLng;
  final DateTime? createdAt;

  JadwalNobar({
    required this.id,
    required this.judulFilm,
    required this.penyelenggara,
    required this.tanggalNobar,
    required this.maksPeserta,
    required this.catatan,
    this.lokasiAlamat,
    this.lokasiLat,
    this.lokasiLng,
    this.createdAt,
  });

  JadwalNobar copyWith({
    String? id,
    String? judulFilm,
    String? penyelenggara,
    DateTime? tanggalNobar,
    int? maksPeserta,
    String? catatan,
    String? lokasiAlamat,
    double? lokasiLat,
    double? lokasiLng,
    DateTime? createdAt,
  }) {
    return JadwalNobar(
      id: id ?? this.id,
      judulFilm: judulFilm ?? this.judulFilm,
      penyelenggara: penyelenggara ?? this.penyelenggara,
      tanggalNobar: tanggalNobar ?? this.tanggalNobar,
      maksPeserta: maksPeserta ?? this.maksPeserta,
      catatan: catatan ?? this.catatan,
      lokasiAlamat: lokasiAlamat ?? this.lokasiAlamat,
      lokasiLat: lokasiLat ?? this.lokasiLat,
      lokasiLng: lokasiLng ?? this.lokasiLng,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _parseDate(dynamic raw, DateTime fallback) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw) ?? fallback;
    return fallback;
  }

  static double? _parseNullableDouble(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString());
  }

  factory JadwalNobar.fromFirestore(DocumentSnapshot<JsonMap> doc) {
    final data = doc.data() ?? {};
    final rawMaks = data['maksPeserta'];
    final int maks = rawMaks is num
        ? rawMaks.toInt()
        : int.tryParse(rawMaks?.toString() ?? '') ?? 10;

    return JadwalNobar(
      id: doc.id,
      judulFilm: (data['judulFilm'] ?? '-').toString(),
      penyelenggara: (data['penyelenggara'] ?? '-').toString(),
      tanggalNobar: _parseDate(data['tanggalNobar'], DateTime.now()),
      maksPeserta: maks,
      catatan: (data['catatan'] ?? '').toString(),
      lokasiAlamat: data['lokasiAlamat'] as String?,
      lokasiLat: _parseNullableDouble(data['lokasiLat']),
      lokasiLng: _parseNullableDouble(data['lokasiLng']),
      createdAt: data['createdAt'] != null
          ? _parseDate(data['createdAt'], DateTime.now())
          : null,
    );
  }

  /// Payload untuk membuat dokumen baru (add).
  JsonMap toMap() {
    return {
      'judulFilm': judulFilm,
      'penyelenggara': penyelenggara,
      'tanggalNobar': Timestamp.fromDate(tanggalNobar),
      'maksPeserta': maksPeserta,
      'catatan': catatan,
      'lokasiAlamat': lokasiAlamat,
      'lokasiLat': lokasiLat,
      'lokasiLng': lokasiLng,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Payload untuk memperbarui dokumen (update) tanpa menimpa createdAt.
  JsonMap toUpdateMap() {
    return {
      'judulFilm': judulFilm,
      'penyelenggara': penyelenggara,
      'tanggalNobar': Timestamp.fromDate(tanggalNobar),
      'maksPeserta': maksPeserta,
      'catatan': catatan,
      'lokasiAlamat': lokasiAlamat,
      'lokasiLat': lokasiLat,
      'lokasiLng': lokasiLng,
    };
  }
}
