// Halaman kedua peta OpenStreetMap yang menampilkan semua marker lokasi tersimpan
// dan mengembalikan address, latitude, serta longitude via Navigator.pop.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mymovielist_103082400033/controllers/lokasi_controller.dart';
import 'package:mymovielist_103082400033/models/lokasi_tersimpan.dart';

class PilihLokasiMapPage extends StatefulWidget {
  final LokasiController controller;
  final List<LokasiTersimpan> markerTersimpan;
  final LatLng? initialCenter;

  const PilihLokasiMapPage({
    super.key,
    required this.controller,
    required this.markerTersimpan,
    this.initialCenter,
  });

  @override
  State<PilihLokasiMapPage> createState() => _PilihLokasiMapPageState();
}

class _PilihLokasiMapPageState extends State<PilihLokasiMapPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  late LatLng _titikTerpilih;
  String _alamatTerpilih = '';
  String _errorAlamat = '';
  String _errorCari = '';
  bool _isLoadingAlamat = false;
  bool _isSearching = false;
  HasilCariList _hasilPencarian = [];
  int _reverseRequestId = 0;

  @override
  void initState() {
    super.initState();
    _titikTerpilih =
        widget.initialCenter ??
        (widget.markerTersimpan.isNotEmpty
            ? LatLng(
                widget.markerTersimpan.first.latitude,
                widget.markerTersimpan.first.longitude,
              )
            : LokasiController.defaultCenter);
    _ambilAlamat(_titikTerpilih);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String get _teksKoordinat =>
      '${_titikTerpilih.latitude.toStringAsFixed(6)}, ${_titikTerpilih.longitude.toStringAsFixed(6)}';

  String get _alamatEfektif {
    final bersih = _alamatTerpilih.trim();
    if (bersih.isNotEmpty) return bersih;
    return 'Koordinat: $_teksKoordinat';
  }

  String _formatError(Object error) {
    if (error is TimeoutException) {
      return 'Koneksi ke Nominatim timeout. Coba ulangi.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  void _pindahPeta(LatLng titik, double zoom) {
    _mapController.move(titik, zoom);
  }

  Future<void> _ambilAlamat(LatLng point, {String? alamatAwal}) async {
    final requestId = ++_reverseRequestId;
    setState(() {
      _titikTerpilih = point;
      _errorAlamat = '';
      if (alamatAwal != null && alamatAwal.trim().isNotEmpty) {
        _alamatTerpilih = alamatAwal.trim();
        _isLoadingAlamat = false;
      } else {
        _isLoadingAlamat = true;
      }
    });

    if (alamatAwal != null && alamatAwal.trim().isNotEmpty) return;

    try {
      final alamat = await widget.controller.reverseGeocode(point);
      if (!mounted || requestId != _reverseRequestId) return;
      setState(() {
        _alamatTerpilih = alamat;
        _isLoadingAlamat = false;
      });
    } catch (e) {
      if (!mounted || requestId != _reverseRequestId) return;
      setState(() {
        _alamatTerpilih = '';
        _errorAlamat = _formatError(e);
        _isLoadingAlamat = false;
      });
    }
  }

  Future<void> _jalankanPencarian() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _errorCari = '';
    });

    try {
      final hasil = await widget.controller.cariAlamat(_searchController.text);
      if (!mounted) return;
      setState(() {
        _hasilPencarian = hasil;
        if (hasil.isEmpty) {
          _errorCari =
              'Lokasi "${_searchController.text.trim()}" tidak ditemukan.';
        }
        _isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasilPencarian = [];
        _errorCari = _formatError(e);
        _isSearching = false;
      });
    }
  }

  void _kembaliDenganLokasi() {
    Navigator.pop<HasilLokasi>(
      context,
      HasilLokasi(
        address: _alamatEfektif,
        latitude: _titikTerpilih.latitude,
        longitude: _titikTerpilih.longitude,
      ),
    );
  }

  void _tampilkanInfoMarker(LokasiTersimpan lokasi) {
    final labelSumber = lokasi.sumber == SumberLokasi.film
        ? 'Film (SQLite)'
        : 'Nobar (Firestore)';
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$labelSumber • ${lokasi.namaTarget}\n${lokasi.address}'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  List<Marker> _bangunDaftarMarker() {
    final List<Marker> markers = [];

    // Seluruh marker lokasi yang sudah tersimpan di SQLite & Firestore.
    for (final item in widget.markerTersimpan) {
      final warna = item.sumber == SumberLokasi.film
          ? Colors.indigo.shade700
          : Colors.teal.shade700;
      markers.add(
        Marker(
          point: LatLng(item.latitude, item.longitude),
          width: 40,
          height: 40,
          child: Tooltip(
            message: item.namaTarget,
            child: GestureDetector(
              onTap: () => _tampilkanInfoMarker(item),
              child: Icon(Icons.location_on, color: warna, size: 36),
            ),
          ),
        ),
      );
    }

    // Marker merah untuk titik baru yang sedang dipilih.
    markers.add(
      Marker(
        point: _titikTerpilih,
        width: 46,
        height: 46,
        child: const Icon(Icons.location_on, color: Colors.red, size: 44),
      ),
    );

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Titik di Peta')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _jalankanPencarian(),
                    decoration: InputDecoration(
                      hintText: 'Cari bioskop / lokasi (mis. XXI Surabaya)',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: IconButton(
                        tooltip: 'Bersihkan',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _hasilPencarian = [];
                            _errorCari = '';
                          });
                        },
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSearching ? null : _jalankanPencarian,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Cari'),
                ),
              ],
            ),
          ),
          if (_isSearching)
            const LinearProgressIndicator(minHeight: 2)
          else if (_errorCari.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorCari,
                  style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                ),
              ),
            )
          else if (_hasilPencarian.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 150),
              child: Card(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _hasilPencarian.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _hasilPencarian[index];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined, size: 18),
                      title: Text(
                        item.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        setState(() {
                          _hasilPencarian = [];
                          _errorCari = '';
                        });
                        _pindahPeta(item.titik, 15.0);
                        _ambilAlamat(item.titik, alamatAwal: item.nama);
                      },
                    );
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _LegendItem(color: Colors.red, label: 'Titik baru'),
                _LegendItem(
                  color: Colors.indigo.shade700,
                  label: 'Film (SQLite)',
                ),
                _LegendItem(
                  color: Colors.teal.shade700,
                  label: 'Nobar (Firestore)',
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _titikTerpilih,
                    initialZoom: 13.0,
                    onTap: (_, point) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _hasilPencarian = [];
                        _errorCari = '';
                      });
                      _ambilAlamat(point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.mymovielist_103082400033',
                    ),
                    MarkerLayer(markers: _bangunDaftarMarker()),
                    SimpleAttributionLayer(
                      alignment: Alignment.bottomLeft,
                      builder: (_) => const Text('OpenStreetMap contributors'),
                    ),
                  ],
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'zoom_in_picker',
                        tooltip: 'Perbesar Peta',
                        onPressed: () {
                          final zoom = (_mapController.camera.zoom + 1).clamp(
                            3.0,
                            19.0,
                          );
                          _pindahPeta(_mapController.camera.center, zoom);
                        },
                        child: const Icon(Icons.add),
                      ),
                      const SizedBox(height: 6),
                      FloatingActionButton.small(
                        heroTag: 'zoom_out_picker',
                        tooltip: 'Perkecil Peta',
                        onPressed: () {
                          final zoom = (_mapController.camera.zoom - 1).clamp(
                            3.0,
                            19.0,
                          );
                          _pindahPeta(_mapController.camera.center, zoom);
                        },
                        child: const Icon(Icons.remove),
                      ),
                      const SizedBox(height: 6),
                      FloatingActionButton.small(
                        heroTag: 'reset_center_picker',
                        tooltip: 'Pusat Surabaya',
                        onPressed: () {
                          _pindahPeta(LokasiController.defaultCenter, 13.0);
                          _ambilAlamat(LokasiController.defaultCenter);
                        },
                        child: const Icon(Icons.my_location),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.all(10),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.pin_drop_outlined,
                        size: 18,
                        color: Colors.red.shade600,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Koordinat: $_teksKoordinat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_errorAlamat.isNotEmpty)
                        IconButton(
                          tooltip: 'Muat ulang alamat',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.refresh, size: 18),
                          onPressed: () => _ambilAlamat(_titikTerpilih),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (_isLoadingAlamat)
                    const Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Mengambil nama alamat dari Nominatim...',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    )
                  else if (_errorAlamat.isNotEmpty)
                    Text(
                      _errorAlamat,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade700,
                      ),
                    )
                  else
                    Text(
                      _alamatTerpilih.isEmpty
                          ? 'Ketuk peta untuk memilih titik lokasi.'
                          : _alamatTerpilih,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingAlamat ? null : _kembaliDenganLokasi,
                      icon: const Icon(Icons.check),
                      label: const Text('Pilih Lokasi Ini'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on, size: 14, color: color),
        const SizedBox(width: 2),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
