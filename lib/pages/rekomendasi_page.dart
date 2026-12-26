// Halaman tab Rekomendasi Film yang terhubung ke REST API mockapi.io via HttpController.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/http_controller.dart';
import 'package:mymovielist_103082400033/models/rekomendasi_film.dart';
import 'package:mymovielist_103082400033/widgets/chip_filter.dart';

class RekomendasiPage extends StatelessWidget {
  const RekomendasiPage({super.key});

  void _konfirmasiHapus(
    BuildContext context,
    HttpController controller,
    RekomendasiFilm item,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Rekomendasi'),
          content: Text('Hapus rekomendasi "${item.judul}" dari API?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('BATAL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                controller.hapusRekomendasi(item.id);
              },
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );
  }

  void _bukaFormSheet(
    BuildContext context,
    HttpController controller, {
    RekomendasiFilm? itemAwal,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormRekomendasiSheet(
        controller: controller,
        itemAwal: itemAwal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<HttpController>()
        ? Get.find<HttpController>()
        : Get.put(HttpController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Film'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data API',
            icon: const Icon(Icons.refresh),
            onPressed: c.fetchRekomendasi,
          ),
        ],
      ),
      body: Obx(() {
        // 1. Kondisi Loading
        if (c.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Memuat rekomendasi film dari API...'),
              ],
            ),
          );
        }

        // 2. Kondisi Error
        if (c.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off,
                    size: 56,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal Memuat Data',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: c.fetchRekomendasi,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        // 3. Kondisi Data Kosong
        if (c.daftarRekomendasi.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.fetchRekomendasi,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.55,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.movie_filter_outlined,
                        size: 56,
                        color: Colors.indigo.shade200,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada rekomendasi film.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tekan tombol + untuk menambah rekomendasi baru.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // 4. Kondisi Data Berhasil Dimuat (ListView)
        return RefreshIndicator(
          onRefresh: c.fetchRekomendasi,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 84),
            itemCount: c.daftarRekomendasi.length,
            itemBuilder: (context, index) {
              final item = c.daftarRekomendasi[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.judul,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${item.genre} • ${item.tahunRilis}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.star,
                                          size: 14,
                                          color: Colors.amber.shade700,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          item.ratingRekomendasi
                                              .toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Rekomendasi',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            onPressed: () => _bukaFormSheet(
                              context,
                              c,
                              itemAwal: item,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus Rekomendasi',
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Colors.red.shade600,
                            ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            onPressed: () => _konfirmasiHapus(context, c, item),
                          ),
                        ],
                      ),
                      if (item.sinopsis.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          item.sinopsis,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Diusulkan oleh: ${item.pengusul}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.indigo.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaFormSheet(context, c),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FormRekomendasiSheet extends StatefulWidget {
  final HttpController controller;
  final RekomendasiFilm? itemAwal;

  const _FormRekomendasiSheet({
    required this.controller,
    this.itemAwal,
  });

  @override
  State<_FormRekomendasiSheet> createState() => _FormRekomendasiSheetState();
}

class _FormRekomendasiSheetState extends State<_FormRekomendasiSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _tahunController;
  late final TextEditingController _ratingController;
  late final TextEditingController _pengusulController;
  late final TextEditingController _sinopsisController;
  late String _selectedGenre;

  String? _errorJudul;
  String? _errorTahun;
  String? _errorRating;
  String? _errorPengusul;

  bool get _isEdit => widget.itemAwal != null;

  @override
  void initState() {
    super.initState();
    final item = widget.itemAwal;
    _judulController = TextEditingController(text: item?.judul ?? '');
    _tahunController = TextEditingController(
      text: item != null ? item.tahunRilis.toString() : '2026',
    );
    _ratingController = TextEditingController(
      text: item != null ? item.ratingRekomendasi.toStringAsFixed(1) : '8.0',
    );
    _pengusulController = TextEditingController(text: item?.pengusul ?? '');
    _sinopsisController = TextEditingController(text: item?.sinopsis ?? '');
    _selectedGenre =
        (item != null && ChipFilter.daftarGenre.contains(item.genre))
            ? item.genre
            : ChipFilter.daftarGenre.first;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _tahunController.dispose();
    _ratingController.dispose();
    _pengusulController.dispose();
    _sinopsisController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final judul = _judulController.text.trim();
    final tahun = int.tryParse(_tahunController.text.trim());
    final rating = double.tryParse(
      _ratingController.text.trim().replaceAll(',', '.'),
    );
    final pengusul = _pengusulController.text.trim();
    final sinopsis = _sinopsisController.text.trim();

    setState(() {
      _errorJudul =
          judul.length < 2 ? 'Judul wajib diisi minimal 2 karakter' : null;
      _errorTahun = (tahun == null || tahun < 1900 || tahun > 2100)
          ? 'Tahun harus 1900 - 2100'
          : null;
      _errorRating = (rating == null || rating < 0 || rating > 10)
          ? 'Rating harus 0.0 - 10.0'
          : null;
      _errorPengusul = pengusul.length < 2 ? 'Nama pengusul wajib diisi' : null;
    });

    if (_errorJudul != null ||
        _errorTahun != null ||
        _errorRating != null ||
        _errorPengusul != null) {
      return;
    }

    final payload = RekomendasiFilm(
      id: widget.itemAwal?.id ?? '',
      judul: judul,
      genre: _selectedGenre,
      tahunRilis: tahun!,
      ratingRekomendasi: rating!,
      pengusul: pengusul,
      sinopsis: sinopsis,
    );

    final sukses = _isEdit
        ? await widget.controller.updateRekomendasi(widget.itemAwal!.id, payload)
        : await widget.controller.tambahRekomendasi(payload);

    // Tutup sheet hanya jika request 2xx berhasil agar input tidak hilang saat gagal.
    if (sukses && mounted) {
      Navigator.of(context).pop();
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
              _isEdit ? 'Edit Rekomendasi' : 'Tambah Rekomendasi',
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
                if (val != null) setState(() => _selectedGenre = val);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tahunController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Tahun Rilis',
                      border: const OutlineInputBorder(),
                      errorText: _errorTahun,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _ratingController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Rating (0-10)',
                      border: const OutlineInputBorder(),
                      errorText: _errorRating,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pengusulController,
              decoration: InputDecoration(
                labelText: 'Pengusul',
                border: const OutlineInputBorder(),
                errorText: _errorPengusul,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sinopsisController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Sinopsis Singkat',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final sibuk = widget.controller.isSubmitting.value;
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          sibuk ? null : () => Navigator.of(context).pop(),
                      child: const Text('BATAL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: sibuk ? null : _simpan,
                      child: sibuk
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEdit ? 'PERBARUI' : 'SIMPAN'),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
