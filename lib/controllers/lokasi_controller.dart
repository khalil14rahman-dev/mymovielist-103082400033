// Controller Nominatim OpenStreetMap via http serta integrasi lokasi ke Film (SQLite) dan Nobar (Firestore).

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/controllers/nobar_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/models/jadwal_nobar.dart';
import 'package:mymovielist_103082400033/models/lokasi_tersimpan.dart';

class HasilCariLokasi {
  final String nama;
  final LatLng titik;

  const HasilCariLokasi({
    required this.nama,
    required this.titik,
  });
}

typedef HasilCariList = List<HasilCariLokasi>;

class LokasiController extends GetxController {
  // Titik awal peta di pusat Kota Surabaya.
  static const LatLng defaultCenter = LatLng(-7.2575, 112.7521);
  static const Duration _timeout = Duration(seconds: 12);

  /// Header User-Agent hanya ditambahkan di non-web karena browser membatasi override header ini.
  Map<String, String> _headers() {
    if (kIsWeb) {
      return const {'Accept': 'application/json'};
    }
    return const {
      'Accept': 'application/json',
      'User-Agent': 'MyMovieList/1.0 (com.example.mymovielist_103082400033)',
    };
  }

  /// Mengambil alamat teks dari koordinat lewat endpoint reverse Nominatim.
  Future<String> reverseGeocode(LatLng point) async {
    final url =
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${point.latitude}&lon=${point.longitude}&accept-language=id';
    final response =
        await http.get(Uri.parse(url), headers: _headers()).timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal memuat alamat (HTTP ${response.statusCode}).');
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! JsonMap) {
      throw const FormatException('Respons alamat tidak valid.');
    }

    final displayName = (decoded['display_name'] ?? '').toString().trim();
    if (displayName.isNotEmpty) return displayName;

    return 'Koordinat: ${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
  }

  /// Mencari tempat/bioskop berdasarkan kata kunci lewat endpoint search Nominatim.
  Future<HasilCariList> cariAlamat(String query) async {
    final q = query.trim();
    if (q.length < 3) {
      throw Exception('Ketik minimal 3 karakter untuk mencari lokasi.');
    }

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'q': q,
      'accept-language': 'id',
      'limit': '5',
    });
    final response = await http.get(uri, headers: _headers()).timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Pencarian gagal (HTTP ${response.statusCode}).');
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Format hasil pencarian tidak valid.');
    }

    final HasilCariList hasil = [];
    for (final item in decoded) {
      if (item is JsonMap) {
        final lat = double.tryParse((item['lat'] ?? '').toString());
        final lon = double.tryParse((item['lon'] ?? '').toString());
        final nama = (item['display_name'] ?? '').toString().trim();
        if (lat != null && lon != null && nama.isNotEmpty) {
          hasil.add(HasilCariLokasi(nama: nama, titik: LatLng(lat, lon)));
        }
      }
    }
    return hasil;
  }

  /// Menggabungkan lokasi tersimpan dari SQLite (films) dan Firestore (jadwal_nobar).
  List<LokasiTersimpan> gabungkanLokasi(
    List<Film> films,
    NobarList nobarItems,
  ) {
    final List<LokasiTersimpan> hasil = [];

    for (final film in films) {
      if (film.lokasiLat != null && film.lokasiLng != null) {
        final alamat = (film.lokasiAlamat ?? '').trim();
        hasil.add(
          LokasiTersimpan(
            sumber: SumberLokasi.film,
            targetId: film.id,
            namaTarget: film.judul,
            address: alamat.isNotEmpty
                ? alamat
                : 'Koordinat: ${film.lokasiLat!.toStringAsFixed(6)}, ${film.lokasiLng!.toStringAsFixed(6)}',
            latitude: film.lokasiLat!,
            longitude: film.lokasiLng!,
          ),
        );
      }
    }

    for (final nobar in nobarItems) {
      if (nobar.lokasiLat != null && nobar.lokasiLng != null) {
        final alamat = (nobar.lokasiAlamat ?? '').trim();
        hasil.add(
          LokasiTersimpan(
            sumber: SumberLokasi.nobar,
            targetId: nobar.id,
            namaTarget: nobar.judulFilm,
            address: alamat.isNotEmpty
                ? alamat
                : 'Koordinat: ${nobar.lokasiLat!.toStringAsFixed(6)}, ${nobar.lokasiLng!.toStringAsFixed(6)}',
            latitude: nobar.lokasiLat!,
            longitude: nobar.lokasiLng!,
          ),
        );
      }
    }

    return hasil;
  }

  /// Menyimpan HasilLokasi ke data Film lokal (SQLite).
  Future<void> simpanKeFilm(Film film, HasilLokasi hasil) async {
    final filmController = Get.find<FilmController>();
    final filmUpdate = film.copyWith(
      lokasiAlamat: hasil.address,
      lokasiLat: hasil.latitude,
      lokasiLng: hasil.longitude,
    );
    await filmController.updateFilm(filmUpdate);
  }

  /// Menyimpan HasilLokasi ke data Jadwal Nobar (Cloud Firestore).
  Future<bool> simpanKeNobar(JadwalNobar nobar, HasilLokasi hasil) async {
    final nobarController = Get.isRegistered<NobarController>()
        ? Get.find<NobarController>()
        : Get.put(NobarController());
    final nobarUpdate = nobar.copyWith(
      lokasiAlamat: hasil.address,
      lokasiLat: hasil.latitude,
      lokasiLng: hasil.longitude,
    );
    return nobarController.updateNobar(nobar.id, nobarUpdate);
  }
}
