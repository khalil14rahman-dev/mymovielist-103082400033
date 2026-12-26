// Controller Cloud Firestore untuk mengelola data jadwal nobar secara real-time.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/models/jadwal_nobar.dart';

typedef NobarList = List<JadwalNobar>;

class NobarController extends GetxController {
  static const String collectionName = 'jadwal_nobar';

  final CollectionReference<JsonMap> _collection =
      FirebaseFirestore.instance.collection(collectionName);

  void _tampilkanSnackbar(String judul, String pesan, Color warna) {
    Get.snackbar(
      judul,
      pesan,
      backgroundColor: warna,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  String _formatError(Object error) {
    if (error is FirebaseException) {
      return error.message ?? 'Kesalahan Firestore (${error.code}).';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  /// Stream real-time seluruh dokumen jadwal_nobar dari Cloud Firestore.
  Stream<NobarList> streamNobar() {
    return _collection.snapshots().map((snapshot) {
      final NobarList items = [];
      for (final doc in snapshot.docs) {
        items.add(JadwalNobar.fromFirestore(doc));
      }
      items.sort((a, b) {
        final waktuA = a.createdAt ?? a.tanggalNobar;
        final waktuB = b.createdAt ?? b.tanggalNobar;
        return waktuB.compareTo(waktuA);
      });
      return items;
    });
  }

  /// Menambahkan dokumen jadwal nobar baru ke Firestore.
  Future<bool> tambahNobar(JadwalNobar data) async {
    try {
      await _collection.add(data.toMap());
      _tampilkanSnackbar(
        'Berhasil',
        'Jadwal nobar "${data.judulFilm}" ditambahkan ke Firestore.',
        Colors.green.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Gagal Menambah',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    }
  }

  /// Memperbarui dokumen jadwal nobar berdasarkan ID dokumen Firestore.
  Future<bool> updateNobar(String id, JadwalNobar data) async {
    try {
      await _collection.doc(id).update(data.toUpdateMap());
      _tampilkanSnackbar(
        'Diperbarui',
        'Jadwal nobar "${data.judulFilm}" berhasil diperbarui.',
        Colors.blue.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Gagal Memperbarui',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    }
  }

  /// Menghapus dokumen jadwal nobar berdasarkan ID dokumen Firestore.
  Future<bool> hapusNobar(String id, String judulFilm) async {
    try {
      await _collection.doc(id).delete();
      _tampilkanSnackbar(
        'Dihapus',
        'Jadwal nobar "$judulFilm" telah dihapus dari Firestore.',
        Colors.red.shade600,
      );
      return true;
    } catch (e) {
      _tampilkanSnackbar(
        'Gagal Menghapus',
        _formatError(e),
        Colors.red.shade700,
      );
      return false;
    }
  }
}
