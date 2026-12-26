// Halaman utama tab Lokasi: ListView daftar lokasi tersimpan (SQLite + Firestore)
// dengan FloatingActionButton yang membuka PilihLokasiMapPage dan menerima hasil Navigator.pop.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';
import 'package:mymovielist_103082400033/controllers/lokasi_controller.dart';
import 'package:mymovielist_103082400033/controllers/nobar_controller.dart';
import 'package:mymovielist_103082400033/models/film.dart';
import 'package:mymovielist_103082400033/models/jadwal_nobar.dart';
import 'package:mymovielist_103082400033/models/lokasi_tersimpan.dart';
import 'package:mymovielist_103082400033/pages/film_detail_page.dart';
import 'package:mymovielist_103082400033/pages/pilih_lokasi_map_page.dart';

class LokasiPage extends StatefulWidget {
  const LokasiPage({super.key});

  @override
  State<LokasiPage> createState() => _LokasiPageState();
}

class _LokasiPageState extends State<LokasiPage> {
  late final LokasiController _lokasiController;
  late final FilmController _filmController;
  late final NobarController _nobarController;
  late final Stream<NobarList> _nobarStream;

  @override
  void initState() {
    super.initState();
    _lokasiController = Get.isRegistered<LokasiController>()
        ? Get.find<LokasiController>()
        : Get.put(LokasiController());
    _filmController = Get.find<FilmController>();
    _nobarController = Get.isRegistered<NobarController>()
        ? Get.find<NobarController>()
        : Get.put(NobarController());
    _nobarStream = _nobarController.streamNobar();
  }

  Future<void> _bukaPeta(
    List<LokasiTersimpan> daftarLokasi,
    NobarList nobarItems, {
    LatLng? initialCenter,
  }) async {
    final hasil = await Navigator.push<HasilLokasi>(
      context,
      MaterialPageRoute(
        builder: (_) => PilihLokasiMapPage(
          controller: _lokasiController,
          markerTersimpan: daftarLokasi,
          initialCenter: initialCenter,
        ),
      ),
    );

    if (hasil == null || !mounted) return;
    _tampilkanSheetSimpanLokasi(hasil, nobarItems);
  }

  void _tampilkanSheetSimpanLokasi(HasilLokasi hasil, NobarList nobarItems) {
    final List<Film> films = _filmController.daftarFilm.toList();
    if (films.isEmpty && nobarItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tambahkan minimal 1 Film atau Jadwal Nobar terlebih dahulu untuk menyimpan lokasi.',
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.65,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simpan Lokasi Terpilih Ke:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  hasil.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Text(
                  'Lat: ${hasil.latitude.toStringAsFixed(6)}, Lng: ${hasil.longitude.toStringAsFixed(6)}',
                  style: TextStyle(fontSize: 11, color: Colors.teal.shade800),
                ),
                const Divider(height: 20),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (films.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Film Pribadi (SQLite)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade700,
                            ),
                          ),
                        ),
                        for (final Film film in films)
                          ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.movie_outlined,
                              color: Colors.indigo.shade700,
                            ),
                            title: Text(
                              film.judul,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text('${film.genre} • ${film.rating.toStringAsFixed(1)}'),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _lokasiController.simpanKeFilm(film, hasil);
                            },
                          ),
                      ],
                      if (nobarItems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Jadwal Nobar (Cloud Firestore)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal.shade700,
                            ),
                          ),
                        ),
                        for (final JadwalNobar nobar in nobarItems)
                          ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.groups_outlined,
                              color: Colors.teal.shade700,
                            ),
                            title: Text(
                              nobar.judulFilm,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              'Penyelenggara: ${nobar.penyelenggara}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _lokasiController.simpanKeNobar(nobar, hasil);
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<NobarList>(
      stream: _nobarStream,
      builder: (context, snapshot) {
        final NobarList nobarItems = snapshot.data ?? [];

        return Obx(() {
          final List<Film> films = _filmController.daftarFilm.toList();
          final List<LokasiTersimpan> daftarLokasi =
              _lokasiController.gabungkanLokasi(films, nobarItems);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Daftar Lokasi'),
            ),
            body: Builder(
              builder: (context) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    daftarLokasi.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (daftarLokasi.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 56,
                            color: Colors.indigo.shade200,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada lokasi tersimpan.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tekan tombol peta di kanan bawah untuk memilih titik bioskop atau lokasi nobar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: daftarLokasi.length,
                  itemBuilder: (context, index) {
                    final item = daftarLokasi[index];
                    final isFilm = item.sumber == SumberLokasi.film;
                    final warna =
                        isFilm ? Colors.indigo.shade700 : Colors.teal.shade700;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          if (isFilm) {
                            Get.to(() => FilmDetailPage(filmId: item.targetId));
                          } else {
                            _bukaPeta(
                              daftarLokasi,
                              nobarItems,
                              initialCenter:
                                  LatLng(item.latitude, item.longitude),
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: warna.withValues(alpha: 0.12),
                                child: Icon(
                                  isFilm ? Icons.movie : Icons.groups,
                                  color: warna,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.namaTarget,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                warna.withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            isFilm ? 'SQLite' : 'Firestore',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: warna,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.address,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lat: ${item.latitude.toStringAsFixed(6)} • Lng: ${item.longitude.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Lihat di Peta',
                                icon: Icon(
                                  Icons.pin_drop_outlined,
                                  color: warna,
                                  size: 20,
                                ),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _bukaPeta(
                                  daftarLokasi,
                                  nobarItems,
                                  initialCenter:
                                      LatLng(item.latitude, item.longitude),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
              tooltip: 'Pilih Lokasi di Peta',
              onPressed: () => _bukaPeta(daftarLokasi, nobarItems),
              child: const Icon(Icons.add_location_alt),
            ),
          );
        });
      },
    );
  }
}
