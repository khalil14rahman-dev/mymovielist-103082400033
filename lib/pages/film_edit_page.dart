// Halaman edit film dengan form ter-prefill, validasi judul, mempertahankan lokasi, tombol BATAL, dan PERBARUI.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';

class FilmEditPage extends StatefulWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;
  late String _selectedGenre;
  late double _rating;
  late DateTime _tanggalTonton;
  String? _errorJudul;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.film.judul);
    _catatanController = TextEditingController(text: widget.film.catatan);
    _selectedGenre = ChipFilter.daftarGenre.contains(widget.film.genre)
        ? widget.film.genre
        : ChipFilter.daftarGenre.first;
    _rating = widget.film.rating.clamp(0.0, 10.0);
    _tanggalTonton = widget.film.tglTonton;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _simpanPerubahan() {
    final c = Get.find<FilmController>();
    final judulTrim = _judulController.text.trim();

    if (judulTrim.length < 2) {
      setState(() {
        _errorJudul = 'Judul wajib diisi minimal 2 karakter';
      });
      c.tampilkanErrorValidasi('Judul film minimal 2 karakter.');
      return;
    }

    final filmUpdate = Film(
      id: widget.film.id,
      judul: judulTrim,
      genre: _selectedGenre,
      rating: _rating,
      tglTonton: _tanggalTonton,
      catatan: _catatanController.text.trim(),
      posterPath: widget.film.posterPath,
      lokasiAlamat: widget.film.lokasiAlamat,
      lokasiLat: widget.film.lokasiLat,
      lokasiLng: widget.film.lokasiLng,
    );

    c.updateFilm(filmUpdate);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final tanggalFormatted =
        '${_tanggalTonton.day.toString().padLeft(2, '0')}-${_tanggalTonton.month.toString().padLeft(2, '0')}-${_tanggalTonton.year}';
    final adaLokasi = widget.film.lokasiAlamat != null &&
        widget.film.lokasiAlamat!.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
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
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedGenre,
              decoration: const InputDecoration(
                labelText: 'Genre',
                border: OutlineInputBorder(),
              ),
              items: ChipFilter.daftarGenre
                  .map(
                    (g) => DropdownMenuItem<String>(value: g, child: Text(g)),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedGenre = val);
                }
              },
            ),
            const SizedBox(height: 14),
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
                Text('Tanggal Tonton: $tanggalFormatted'),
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
            const SizedBox(height: 14),
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                border: OutlineInputBorder(),
              ),
            ),
            if (adaLokasi) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.teal.shade700,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Lokasi tersimpan: ${widget.film.lokasiAlamat!}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text('BATAL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _simpanPerubahan,
                    child: const Text('PERBARUI'),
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
