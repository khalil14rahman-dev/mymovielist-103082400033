// Halaman tab Jadwal Nobar real-time menggunakan StreamBuilder dan Cloud Firestore.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/nobar_controller.dart';
import 'package:mymovielist_103082400033/models/jadwal_nobar.dart';

class NobarPage extends StatefulWidget {
  const NobarPage({super.key});

  @override
  State<NobarPage> createState() => _NobarPageState();
}

class _NobarPageState extends State<NobarPage> {
  late final NobarController _controller;
  late Stream<NobarList> _nobarStream;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<NobarController>()
        ? Get.find<NobarController>()
        : Get.put(NobarController());
    _nobarStream = _controller.streamNobar();
  }

  String _formatTanggalJam(DateTime dt) {
    final tgl = dt.day.toString().padLeft(2, '0');
    final bln = dt.month.toString().padLeft(2, '0');
    final thn = dt.year.toString();
    final jam = dt.hour.toString().padLeft(2, '0');
    final mnt = dt.minute.toString().padLeft(2, '0');
    return '$tgl-$bln-$thn • $jam:$mnt';
  }

  void _bukaFormSheet({JadwalNobar? itemAwal}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormNobarSheet(
        controller: _controller,
        itemAwal: itemAwal,
      ),
    );
  }

  void _konfirmasiHapus(JadwalNobar item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Jadwal Nobar'),
          content: Text('Hapus jadwal nobar "${item.judulFilm}"?'),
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
                _controller.hapusNobar(item.id, item.judulFilm);
              },
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Nobar'),
      ),
      body: StreamBuilder<NobarList>(
        stream: _nobarStream,
        builder: (context, snapshot) {
          // 1. Kondisi Memuat
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Menghubungkan ke Cloud Firestore...'),
                ],
              ),
            );
          }

          // 2. Kondisi Galat
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 56,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal Memuat Jadwal Nobar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _nobarStream = _controller.streamNobar();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Kondisi Data Kosong
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      size: 56,
                      color: Colors.indigo.shade200,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum ada jadwal nobar.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tekan tombol + untuk membuat jadwal nobar real-time.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }

          // 4. Kondisi Data Real-time (ListView)
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 84),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final adaLokasi = item.lokasiAlamat != null &&
                  item.lokasiAlamat!.trim().isNotEmpty;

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
                                  item.judulFilm,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Penyelenggara: ${item.penyelenggara}',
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
                          IconButton(
                            tooltip: 'Edit Jadwal Nobar',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            onPressed: () => _bukaFormSheet(itemAwal: item),
                          ),
                          IconButton(
                            tooltip: 'Hapus Jadwal Nobar',
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Colors.red.shade600,
                            ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            onPressed: () => _konfirmasiHapus(item),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.event,
                                size: 15,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatTanggalJam(item.tanggalNobar),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_outline,
                                size: 15,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Maks. ${item.maksPeserta} peserta',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (adaLokasi) ...[
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: Colors.teal.shade700,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.lokasiAlamat!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.teal.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (item.catatan.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.catatan,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaFormSheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FormNobarSheet extends StatefulWidget {
  final NobarController controller;
  final JadwalNobar? itemAwal;

  const _FormNobarSheet({
    required this.controller,
    this.itemAwal,
  });

  @override
  State<_FormNobarSheet> createState() => _FormNobarSheetState();
}

class _FormNobarSheetState extends State<_FormNobarSheet> {
  late final TextEditingController _judulController;
  late final TextEditingController _penyelenggaraController;
  late final TextEditingController _maksController;
  late final TextEditingController _catatanController;
  late DateTime _tanggalNobar;

  bool _isSaving = false;
  String? _errorJudul;
  String? _errorPenyelenggara;
  String? _errorMaks;

  bool get _isEdit => widget.itemAwal != null;

  @override
  void initState() {
    super.initState();
    final item = widget.itemAwal;
    _judulController = TextEditingController(text: item?.judulFilm ?? '');
    _penyelenggaraController =
        TextEditingController(text: item?.penyelenggara ?? '');
    _maksController = TextEditingController(
      text: item != null ? item.maksPeserta.toString() : '10',
    );
    _catatanController = TextEditingController(text: item?.catatan ?? '');
    _tanggalNobar = item?.tanggalNobar ??
        DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _judulController.dispose();
    _penyelenggaraController.dispose();
    _maksController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalNobar,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalNobar = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _tanggalNobar.hour,
          _tanggalNobar.minute,
        );
      });
    }
  }

  Future<void> _pilihJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_tanggalNobar),
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalNobar = DateTime(
          _tanggalNobar.year,
          _tanggalNobar.month,
          _tanggalNobar.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _simpan() async {
    final judul = _judulController.text.trim();
    final penyelenggara = _penyelenggaraController.text.trim();
    final maks = int.tryParse(_maksController.text.trim());
    final catatan = _catatanController.text.trim();

    setState(() {
      _errorJudul =
          judul.length < 2 ? 'Judul film minimal 2 karakter' : null;
      _errorPenyelenggara =
          penyelenggara.length < 2 ? 'Nama penyelenggara wajib diisi' : null;
      _errorMaks = (maks == null || maks < 1 || maks > 500)
          ? 'Isi angka 1 - 500'
          : null;
    });

    if (_errorJudul != null ||
        _errorPenyelenggara != null ||
        _errorMaks != null) {
      return;
    }

    setState(() => _isSaving = true);

    final lama = widget.itemAwal;
    final payload = JadwalNobar(
      id: lama?.id ?? '',
      judulFilm: judul,
      penyelenggara: penyelenggara,
      tanggalNobar: _tanggalNobar,
      maksPeserta: maks!,
      catatan: catatan,
      lokasiAlamat: lama?.lokasiAlamat,
      lokasiLat: lama?.lokasiLat,
      lokasiLng: lama?.lokasiLng,
      createdAt: lama?.createdAt,
    );

    final sukses = _isEdit
        ? await widget.controller.updateNobar(lama!.id, payload)
        : await widget.controller.tambahNobar(payload);

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (sukses) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final tgl =
        '${_tanggalNobar.day.toString().padLeft(2, '0')}-${_tanggalNobar.month.toString().padLeft(2, '0')}-${_tanggalNobar.year}';
    final jam =
        '${_tanggalNobar.hour.toString().padLeft(2, '0')}:${_tanggalNobar.minute.toString().padLeft(2, '0')}';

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
              _isEdit ? 'Edit Jadwal Nobar' : 'Tambah Jadwal Nobar',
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
            TextField(
              controller: _penyelenggaraController,
              decoration: InputDecoration(
                labelText: 'Penyelenggara (Nama Fiktif)',
                border: const OutlineInputBorder(),
                errorText: _errorPenyelenggara,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _maksController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Maks. Peserta',
                border: const OutlineInputBorder(),
                errorText: _errorMaks,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(tgl),
                ),
                OutlinedButton.icon(
                  onPressed: _pilihJam,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(jam),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan Nobar',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    child: const Text('BATAL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _simpan,
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEdit ? 'PERBARUI' : 'SIMPAN'),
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
