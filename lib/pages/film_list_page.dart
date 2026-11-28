// Halaman tab Daftar Film dengan chip filter genre, ListView reaktif, FAB, dan dialog form tambah film.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';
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
          onPressed: () => _bukaDialogTambahFilm(context, controller),
        ),
      ),
    );
  }

  void _bukaDialogTambahFilm(BuildContext context, FilmController controller) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _DialogTambahFilm(controller: controller);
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

class _DialogTambahFilm extends StatefulWidget {
  final FilmController controller;

  const _DialogTambahFilm({required this.controller});

  @override
  State<_DialogTambahFilm> createState() => _DialogTambahFilmState();
}

class _DialogTambahFilmState extends State<_DialogTambahFilm> {
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  String _selectedGenre = ChipFilter.daftarGenre.first;
  double _rating = 7.5;
  DateTime _tanggalTonton = DateTime.now();
  String? _errorJudul;

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _simpan() {
    final judulTrim = _judulController.text.trim();
    if (judulTrim.length < 2) {
      setState(() {
        _errorJudul = 'Judul wajib diisi minimal 2 karakter';
      });
      widget.controller.tampilkanErrorValidasi(
        'Judul film minimal 2 karakter.',
      );
      return;
    }

    final filmBaru = Film(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      judul: judulTrim,
      genre: _selectedGenre,
      rating: _rating,
      tglTonton: _tanggalTonton,
      catatan: _catatanController.text.trim(),
    );

    widget.controller.tambahFilm(filmBaru);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Film'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _judulController,
              decoration: InputDecoration(
                labelText: 'Judul Film',
                border: const OutlineInputBorder(),
                errorText: _errorJudul,
              ),
              onChanged: (_) {
                if (_errorJudul != null) {
                  setState(() => _errorJudul = null);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedGenre,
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
                  setState(() => _selectedGenre = val);
                }
              },
            ),
            const SizedBox(height: 12),
            Text('Rating: ${_rating.toStringAsFixed(1)} / 10.0'),
            Slider(
              value: _rating,
              min: 0.0,
              max: 10.0,
              divisions: 20,
              label: _rating.toStringAsFixed(1),
              onChanged: (val) {
                setState(() => _rating = val);
              },
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Tanggal: ${_tanggalTonton.day.toString().padLeft(2, '0')}-${_tanggalTonton.month.toString().padLeft(2, '0')}-${_tanggalTonton.year}',
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _tanggalTonton,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _tanggalTonton = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: const Text('Pilih'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catatanController,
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('BATAL'),
        ),
        ElevatedButton(
          onPressed: _simpan,
          child: const Text('SIMPAN'),
        ),
      ],
    );
  }
}