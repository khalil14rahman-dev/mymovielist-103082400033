// ModalBottomSheet reusable untuk menambah atau mengedit data Film (tampilan identik).

import 'package:flutter/material.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';

class FormFilmSheet extends StatefulWidget {
  final FilmController controller;
  final Film? filmAwal;

  const FormFilmSheet({
    super.key,
    required this.controller,
    this.filmAwal,
  });

  static Future<void> tampilkan(
    BuildContext context, {
    required FilmController controller,
    Film? filmAwal,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FormFilmSheet(
        controller: controller,
        filmAwal: filmAwal,
      ),
    );
  }

  @override
  State<FormFilmSheet> createState() => _FormFilmSheetState();
}

class _FormFilmSheetState extends State<FormFilmSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;
  late String _selectedGenre;
  late double _rating;
  late DateTime _tanggalTonton;
  String? _errorJudul;

  bool get _isEdit => widget.filmAwal != null;

  @override
  void initState() {
    super.initState();
    final film = widget.filmAwal;
    _judulController = TextEditingController(text: film?.judul ?? '');
    _catatanController = TextEditingController(text: film?.catatan ?? '');
    _selectedGenre = (film != null && ChipFilter.daftarGenre.contains(film.genre))
        ? film.genre
        : ChipFilter.daftarGenre.first;
    _rating = film?.rating ?? 7.5;
    _tanggalTonton = film?.tglTonton ?? DateTime.now();
  }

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

    final filmLama = widget.filmAwal;
    final filmHasil = Film(
      id: filmLama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      judul: judulTrim,
      genre: _selectedGenre,
      rating: _rating,
      tglTonton: _tanggalTonton,
      catatan: _catatanController.text.trim(),
      posterPath: filmLama?.posterPath,
      lokasiAlamat: filmLama?.lokasiAlamat,
      lokasiLat: filmLama?.lokasiLat,
      lokasiLng: filmLama?.lokasiLng,
    );

    // Tutup sheet terlebih dahulu agar tidak bentrok dengan Get.snackbar.
    Navigator.of(context).pop();
    if (_isEdit) {
      widget.controller.updateFilm(filmHasil);
    } else {
      widget.controller.tambahFilm(filmHasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              _isEdit ? 'Edit Film' : 'Tambah Film',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('BATAL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _simpan,
                    child: Text(_isEdit ? 'PERBARUI' : 'SIMPAN'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
