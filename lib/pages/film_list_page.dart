// Halaman tab Daftar Film dengan chip filter genre, ListView reaktif SQLite, FAB, dan ModalBottomSheet form film.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';
import 'package:mymovielist_103082400033/widgets/form_film_sheet.dart';
import 'package:mymovielist_103082400033/widgets/kartu_film.dart';

class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  void _tampilkanSnackbarTambah(BuildContext context, FilmController controller) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Mau tambah film?'),
        action: SnackBarAction(
          label: 'TAMBAH',
          onPressed: () => FormFilmSheet.tampilkan(
            context,
            controller: controller,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Film')),
      body: Column(
        children: [
          ChipFilter(),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final films = c.filmTersaring;
              if (films.isEmpty) {
                return const Center(
                  child: Text('Belum ada film untuk filter ini.'),
                );
              }
              return ListView.builder(
                itemCount: films.length,
                itemBuilder: (context, index) {
                  return KartuFilm(film: films[index]);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilkanSnackbarTambah(context, c),
        child: const Icon(Icons.add),
      ),
    );
  }
}
