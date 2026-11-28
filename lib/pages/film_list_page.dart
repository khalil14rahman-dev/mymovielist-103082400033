// Halaman tab Daftar Film dengan chip filter genre, ListView reaktif, FAB, dan dialog form tambah film.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';
import 'package:mymovielist_103082400033/widgets/kartu_film.dart';

class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  void _tampilkanSnackbarTambah(
    BuildContext context,
    FilmController controller,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Mau tambah film?'),
        action: SnackBarAction(
          label: 'TAMBAH',
          onPressed: () => _bukaDialogTambahFilm(context, controller),
        ),
      ),
    );
  }

  void _bukaDialogTambahFilm(BuildContext context, FilmController controller) {
    final judulController = TextEditingController();
    final catatanController = TextEditingController();
    String selectedGenre = ChipFilter.daftarGenre.first;
    double rating = 7.5;
    DateTime tanggalTonton = DateTime.now();
    String? errorJudul;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: const Text('Tambah Film'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: InputDecoration(
                        labelText: 'Judul Film',
                        border: const OutlineInputBorder(),
                        errorText: errorJudul,
                      ),
                      onChanged: (_) {
                        if (errorJudul != null) {
                          setLocalState(() => errorJudul = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedGenre,
                      decoration: const InputDecoration(
                        labelText: 'Genre',
                        border: OutlineInputBorder(),
                      ),
                      items: ChipFilter.daftarGenre
                          .map(
                            (g) => DropdownMenuItem<String>(
                              value: g,
                              child: Text(g),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setLocalState(() => selectedGenre = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('Rating: ${rating.toStringAsFixed(1)} / 10.0'),
                    Slider(
                      value: rating,
                      min: 0.0,
                      max: 10.0,
                      divisions: 20,
                      label: rating.toStringAsFixed(1),
                      onChanged: (val) {
                        setLocalState(() => rating = val);
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Tanggal: ${tanggalTonton.day.toString().padLeft(2, '0')}-${tanggalTonton.month.toString().padLeft(2, '0')}-${tanggalTonton.year}',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: tanggalTonton,
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setLocalState(() => tanggalTonton = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: const Text('Pilih'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: catatanController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    judulController.dispose();
                    catatanController.dispose();
                    Get.back();
                  },
                  child: const Text('BATAL'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final judulTrim = judulController.text.trim();
                    if (judulTrim.length < 2) {
                      setLocalState(() {
                        errorJudul = 'Judul wajib diisi minimal 2 karakter';
                      });
                      controller.tampilkanErrorValidasi(
                        'Judul film minimal 2 karakter.',
                      );
                      return;
                    }

                    final filmBaru = Film(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      judul: judulTrim,
                      genre: selectedGenre,
                      rating: rating,
                      tglTonton: tanggalTonton,
                      catatan: catatanController.text.trim(),
                    );

                    controller.tambahFilm(filmBaru);
                    judulController.dispose();
                    catatanController.dispose();
                    Get.back();
                  },
                  child: const Text('SIMPAN'),
                ),
              ],
            );
          },
        );
      },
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
