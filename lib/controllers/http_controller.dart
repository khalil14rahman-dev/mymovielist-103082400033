// Controller REST API (mockapi.io) untuk mengelola data rekomendasi film via package http.

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mymovielist_103082400033/models/rekomendasi_film.dart';

class HttpController extends GetxController {
  static const String baseUrl =
      'https://6b2f4bea042ffe1cab2fb073.mockapi.io/rekomendasi_film';

  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  final RxList<RekomendasiFilm> daftarRekomendasi = <RekomendasiFilm>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRekomendasi();
  }

  /// Hanya kode status HTTP 2xx (200-299) yang dianggap berhasil.
  bool _isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

  String _formatError(Object error) {
    if (error is TimeoutException) {
      return 'Koneksi timeout. Periksa jaringan internet lalu coba lagi.';
    }
    if (error is http.ClientException) {
      return 'Gagal terhubung ke server API (${error.message}).';
    }
    if (error is FormatException) {
      return 'Format respons server tidak valid.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  void _tampilkanSnackbar(String judul, String pesan, Color warna) {
    Get.snackbar(
      judul,
      pesan,
      backgroundColor: warna,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// GET: Mengambil seluruh data rekomendasi film dari API.
  Future<void> fetchRekomendasi() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await http.get(Uri.parse(baseUrl)).timeout(_timeout);

      if (!_isSuccess(response.statusCode)) {
        throw Exception(
          'Gagal memuat data (HTTP ${response.statusCode}).',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Respons bukan daftar JSON.');
      }

      final List<RekomendasiFilm> hasil = [];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          hasil.add(RekomendasiFilm.fromJson(item));
        }
      }
      daftarRekomendasi.assignAll(hasil);
    } catch (e) {
      errorMessage.value = _formatError(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// POST: Menambahkan rekomendasi film baru ke API.
  Future<bool> tambahRekomendasi(RekomendasiFilm data) async {
    try {
      isSubmitting.value = true;

      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: _jsonHeaders,
            body: jsonEncode(data.toJson()),
          )
          .timeout(_timeout);

      if (!_isSuccess(response.statusCode)) {
        throw Exception(
          'Gagal menambah rekomendasi (HTTP ${response.statusCode}).',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        daftarRekomendasi.add(RekomendasiFilm.fromJson(decoded));
      } else {
        await fetchRekomendasi();
      }

      _tampilkanSnackbar(
        'Berhasil',
        'Rekomendasi "${data.judul}" ditambahkan ke API.',
        Colors.green.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Permintaan Gagal',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// PUT: Memperbarui rekomendasi film berdasarkan ID di API.
  Future<bool> updateRekomendasi(String id, RekomendasiFilm data) async {
    try {
      isSubmitting.value = true;

      final response = await http
          .put(
            Uri.parse('$baseUrl/$id'),
            headers: _jsonHeaders,
            body: jsonEncode(data.toJson()),
          )
          .timeout(_timeout);

      if (!_isSuccess(response.statusCode)) {
        throw Exception(
          'Gagal memperbarui rekomendasi (HTTP ${response.statusCode}).',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      final hasilUpdate = decoded is Map<String, dynamic>
          ? RekomendasiFilm.fromJson(decoded)
          : data;

      final index = daftarRekomendasi.indexWhere((item) => item.id == id);
      if (index != -1) {
        daftarRekomendasi[index] = hasilUpdate;
        daftarRekomendasi.refresh();
      }

      _tampilkanSnackbar(
        'Diperbarui',
        'Rekomendasi "${hasilUpdate.judul}" berhasil diperbarui.',
        Colors.blue.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Permintaan Gagal',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// DELETE: Menghapus rekomendasi film berdasarkan ID di API.
  Future<bool> hapusRekomendasi(String id) async {
    try {
      isSubmitting.value = true;

      final response =
          await http.delete(Uri.parse('$baseUrl/$id')).timeout(_timeout);

      if (!_isSuccess(response.statusCode)) {
        throw Exception(
          'Gagal menghapus rekomendasi (HTTP ${response.statusCode}).',
        );
      }

      final index = daftarRekomendasi.indexWhere((item) => item.id == id);
      final judulDihapus =
          index != -1 ? daftarRekomendasi[index].judul : 'Data';
      daftarRekomendasi.removeWhere((item) => item.id == id);

      _tampilkanSnackbar(
        'Dihapus',
        'Rekomendasi "$judulDihapus" telah dihapus dari API.',
        Colors.red.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Permintaan Gagal',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
