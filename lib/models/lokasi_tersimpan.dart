// Model hasil pemilihan titik peta (return Navigator.pop) dan item gabungan lokasi tersimpan.

enum SumberLokasi { film, nobar }

class HasilLokasi {
  final String address;
  final double latitude;
  final double longitude;

  const HasilLokasi({
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class LokasiTersimpan {
  final SumberLokasi sumber;
  final String targetId;
  final String namaTarget;
  final String address;
  final double latitude;
  final double longitude;

  const LokasiTersimpan({
    required this.sumber,
    required this.targetId,
    required this.namaTarget,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}
