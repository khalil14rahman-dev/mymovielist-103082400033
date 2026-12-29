# MyMovieList — UAS Pemrograman Perangkat Bergerak

Aplikasi Flutter manajemen daftar tontonan pribadi dan penjadwalan nonton bareng (*nobar*) sebagai lanjutan proyek UTS untuk memenuhi seluruh komponen UAS Pemrograman Perangkat Bergerak.

## Identitas Pengembang

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Khalilur Rahman An Nafi |
| **NIM** | 103082400033 |
| **Kelas** | SE-07-02 |
| **Program Studi** | Rekayasa Perangkat Lunak — Telkom University Surabaya |
| **Repositori** | `https://github.com/khalil14rahman-dev/mymovielist-103082400033.git` |

## Ringkasan Fitur & Pembagian Penyimpanan

Aplikasi memisahkan lokasi penyimpanan berdasarkan karakter masing-masing data:

| Modul | Penyimpanan | Target Data | Justifikasi Pemilihan |
| :--- | :--- | :--- | :--- |
| **Soal 1 — Katalog Film Pribadi** | **SQLite (`sqflite`)** | Tabel `films` | Data pribadi milik satu pengguna yang perlu tetap tersedia offline, terstruktur, dan persisten setelah aplikasi ditutup paksa. *(Saat pratinjau harian di Chrome/web digunakan fallback memori sementara karena `sqflite` ditujukan untuk mobile.)* |
| **Soal 2 — Rekomendasi Film Publik** | **REST API (`http` + `mockapi.io`)** | Endpoint `/rekomendasi_film` | Data rekomendasi bersama yang ideal diambil dan dimodifikasi lewat HTTP (`GET`, `POST`, `PUT`, `DELETE`) dengan penanganan status *loading*, kosong, serta error non-`2xx`/offline. |
| **Soal 3 — Jadwal Nonton Bareng** | **Cloud Firestore (`cloud_firestore`)** | Koleksi `jadwal_nobar` (project `mymovielist-uas`) | Data kolaboratif yang membutuhkan pembaruan *real-time* lintas perangkat melalui `StreamBuilder` tanpa *refresh* manual. |
| **Soal 4 — Lokasi Bioskop & Nobar** | **OpenStreetMap (`flutter_map`, `latlong2`, Nominatim via `http`)** | Disimpan ke `films` (SQLite) & `jadwal_nobar` (Firestore) | Menggunakan dua halaman (daftar lokasi + halaman peta multi-marker) dan mengembalikan `address`, `latitude`, serta `longitude` via `Navigator.pop` agar lokasi tetap tersimpan permanen. |

Selain keempat modul UAS di atas, seluruh fitur UTS tetap dipertahankan: ringkasan statistik **Beranda**, form **Profil** (diakses dari ikon profil di Beranda), edit film via *long-press* (`FilmEditPage`), serta pengambilan poster film melalui **Kamera Poster** (`camera`).

## Tampilan Beranda (Setelah Pengujian & Kamera Poster)

![Beranda MyMovieList](docs/screenshots/beranda_sesudah_data.png)

## Implementasi & Bukti Pengujian (Android Emulator `Pixel_6`, API 37)

### Soal 1 — Penyimpanan Lokal SQLite (`sqflite`)

* **Halaman & alur:** Tab **Film** (`lib/pages/film_list_page.dart`) mengelola CRUD penuh ke database lokal melalui `lib/helpers/database_helper.dart` dan `lib/controllers/film_controller.dart` dengan model `lib/models/film.dart`.
* **Fitur utama:** tambah film baru, tombol **Edit** yang membuka `ModalBottomSheet` *pre-filled*, tombol **Delete** dengan dialog konfirmasi sebelum penghapusan berdasarkan `id`, filter genre, *long-press* ke `FilmEditPage` (mempertahankan data lokasi yang sudah tersimpan), serta persistensi setelah aplikasi ditutup paksa (*force close*) dan dibuka kembali.

| Daftar Film (SQLite) | ModalBottomSheet Edit | Dialog Konfirmasi Hapus |
| :---: | :---: | :---: |
| ![Daftar Film](docs/screenshots/soal1_film_list.png) | ![Edit Film](docs/screenshots/soal1_film_edit_sheet.png) | ![Hapus Film](docs/screenshots/soal1_film_delete_dialog.png) |

### Soal 2 — Konsumsi REST API (`mockapi.io`)

* **Halaman & alur:** Tab **Rekomendasi** (`lib/pages/rekomendasi_page.dart`) berkomunikasi dengan `https://6b2f4bea042ffe1cab2fb073.mockapi.io/rekomendasi_film` melalui `lib/controllers/http_controller.dart` dan model `lib/models/rekomendasi_film.dart`.
* **Fitur utama:** operasi `GET`, `POST`, `PUT`, dan `DELETE`, indikator *loading*, tampilan data kosong, validasi respons HTTP di luar `2xx` (tidak dianggap berhasil), serta tampilan error disertai tombol **Coba Lagi** saat perangkat offline (diuji dengan mode pesawat aktif).

| Daftar Rekomendasi Film | Kondisi Error / Offline (Mode Pesawat) |
| :---: | :---: |
| ![Daftar Rekomendasi](docs/screenshots/soal2_rekomendasi_list.png) | ![Error Rekomendasi](docs/screenshots/soal2_rekomendasi_error.png) |

### Soal 3 — Firebase Cloud Firestore Real-time

* **Halaman & alur:** Tab **Nobar** (`lib/pages/nobar_page.dart`) membaca dan memperbarui koleksi `jadwal_nobar` pada project Firebase **`mymovielist-uas`** menggunakan `lib/controllers/nobar_controller.dart` dan model `lib/models/jadwal_nobar.dart`. Inisialisasi Firebase dijalankan di `lib/main.dart` sebelum `runApp(...)` memakai `lib/firebase_options.dart`.
* **Potongan logika stream & CRUD (`lib/controllers/nobar_controller.dart`):**
  ```dart
  Stream<NobarList> streamNobar() {
    return _collection.snapshots().map((snapshot) {
      final NobarList items = [];
      for (final doc in snapshot.docs) {
        items.add(JadwalNobar.fromFirestore(doc));
      }
      items.sort((a, b) {
        final waktuA = a.createdAt ?? a.tanggalNobar;
        final waktuB = b.createdAt ?? b.tanggalNobar;
        return waktuB.compareTo(waktuA);
      });
      return items;
    });
  }
  ```
* Pengurutan dilakukan di sisi Dart agar dokumen yang ditambahkan manual lewat Firebase Console tanpa field `createdAt` tetap langsung tampil. UI menggunakan `StreamBuilder` sehingga perubahan dari Firebase Console langsung tercermin di layar Android tanpa *refresh* manual.

| Daftar Jadwal Nobar | ModalBottomSheet Edit | Sinkronisasi Real-time (Emulator + Console) |
| :---: | :---: | :---: |
| ![Daftar Nobar](docs/screenshots/soal3_nobar_list.png) | ![Edit Nobar](docs/screenshots/soal3_nobar_edit_sheet.png) | ![Real-time Nobar](docs/screenshots/soal3_nobar_realtime.png) |

### Soal 4 — OpenStreetMap Multi-marker & Persistensi Lokasi

* **Arsitektur dua halaman:**
  1. **`LokasiPage`** (`lib/pages/lokasi_page.dart`) menampilkan `ListView` gabungan lokasi tersimpan dari SQLite (`films`) dan Cloud Firestore (`jadwal_nobar`), dilengkapi `FloatingActionButton` untuk membuka halaman peta.
  2. **`PilihLokasiMapPage`** (`lib/pages/pilih_lokasi_map_page.dart`) menampilkan peta OpenStreetMap (`flutter_map` + `latlong2`), pencarian tempat dan *reverse geocoding* lewat endpoint **Nominatim OpenStreetMap** via `http` (`lib/controllers/lokasi_controller.dart`), serta **seluruh marker lokasi tersimpan** (biru indigo untuk Film SQLite, hijau teal untuk Nobar Firestore, dan merah untuk titik baru).
* **Pengembalian data dengan `Navigator.pop` (`lib/pages/pilih_lokasi_map_page.dart`):**
  ```dart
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
  ```
* Nilai `HasilLokasi` (`address`, `latitude`, `longitude`) yang kembali ke `LokasiPage` disimpan ke **Film (SQLite)** atau **Jadwal Nobar (Firestore)** melalui *bottom sheet* dan ikut tampil pada kartu **Lokasi Tonton** di `FilmDetailPage` (`lib/pages/film_detail_page.dart`) maupun kartu jadwal di `NobarPage`.

| Daftar Lokasi (SQLite & Firestore) | Peta Multi-marker OpenStreetMap | Lokasi Tonton di Detail Film |
| :---: | :---: | :---: |
| ![Daftar Lokasi](docs/screenshots/soal4_lokasi_list.png) | ![Peta Multi-marker](docs/screenshots/soal4_peta_multimarker.png) | ![Detail Film Lokasi](docs/screenshots/soal4_film_detail_lokasi.png) |

## Dependensi & Struktur Proyek

Paket utama yang digunakan:
* `get` — manajemen state dan navigasi
* `sqflite` — database SQLite lokal (Android/mobile)
* `http` — komunikasi REST API (`mockapi.io` dan Nominatim OpenStreetMap)
* `firebase_core` (`^5.3.0`) & `cloud_firestore` (`^7.3.0`) — integrasi Firebase Cloud Firestore *real-time*
* `flutter_map` (`^8.4.0`) & `latlong2` (`^0.10.1`) — peta interaktif dan koordinat OpenStreetMap
* `camera` — pengambilan foto poster film pada `FilmDetailPage`

```text
lib/
├── controllers/
│   ├── film_controller.dart
│   ├── http_controller.dart
│   ├── lokasi_controller.dart
│   └── nobar_controller.dart
├── helpers/
│   └── database_helper.dart
├── models/
│   ├── film.dart
│   ├── jadwal_nobar.dart
│   ├── lokasi_tersimpan.dart
│   └── rekomendasi_film.dart
├── pages/
│   ├── beranda_page.dart
│   ├── film_detail_page.dart
│   ├── film_edit_page.dart
│   ├── film_list_page.dart
│   ├── home_page.dart
│   ├── kamera_page.dart
│   ├── lokasi_page.dart
│   ├── nobar_page.dart
│   ├── pilih_lokasi_map_page.dart
│   └── rekomendasi_page.dart
├── widgets/
│   ├── chip_filter.dart
│   └── poster_image.dart
├── firebase_options.dart
└── main.dart
```

## Cara Menjalankan Proyek

1. Clone repositori dan masuk ke folder proyek:
   ```powershell
   git clone [https://github.com/khalil14rahman-dev/mymovielist-103082400033.git](https://github.com/khalil14rahman-dev/mymovielist-103082400033.git)
   cd mymovielist-103082400033
   ```
2. Unduh dependensi Flutter:
   ```powershell
   flutter pub get
   ```
3. **Konfigurasi Firebase lokal (wajib):** File `android/app/google-services.json` sengaja tidak diunggah ke repositori publik (tercantum di `.gitignore`). Sebelum melakukan build Android, tempatkan `google-services.json` milik project Firebase Anda di `android/app/`, atau jalankan `dart pub global run flutterfire_cli:flutterfire configure` untuk menghubungkan project Firebase sendiri.
4. Pastikan `android/app/src/main/AndroidManifest.xml` memiliki izin `INTERNET` dan `CAMERA` (sudah tersedia pada repositori).
5. Jalankan analisis statis, unit test, lalu jalankan di emulator/perangkat Android:
   ```powershell
   flutter analyze
   flutter test
   flutter run -d <id_device_android>
   ```

## Hasil Pengujian Teknis

* `flutter analyze`: `No issues found!`
* `flutter test`: `All tests passed!` (5 unit test UTS lulus)
* Pengujian native pada **Android Emulator `Pixel_6` (`emulator-5554`, Android 17 / API 37)**:
  * CRUD SQLite & persistensi setelah *force close* berhasil.
  * REST API `mockapi.io` (GET/POST/PUT/DELETE, loading, error mode pesawat + *Coba Lagi*) berhasil.
  * Cloud Firestore `jadwal_nobar` sinkronisasi *real-time* dari Console berhasil.
  * OpenStreetMap multi-marker, pencarian Nominatim, pengembalian `Navigator.pop`, serta penyimpanan lokasi ke SQLite dan Firestore berhasil.
  * Kamera Poster dan tampilan statistik Beranda berjalan normal.

## Kendala & Solusi

| Kendala | Penyebab | Solusi |
| :--- | :--- | :--- |
| **`IllegalArgumentException: this and base files have different roots`** saat build Android | Lokasi proyek berada di drive `D:\`, sedangkan Pub Cache berada di `C:\`, sehingga penutupan *incremental cache* Kotlin pada `:firebase_core:compileDebugKotlin` dan `:camera_android_camerax:compileDebugKotlin` gagal. | Menambahkan `kotlin.incremental=false` pada `android/gradle.properties`, lalu menjalankan `flutter clean`, `flutter pub get`, dan `flutter run -d emulator-5554`. |
| **`SimpleAttributionWidget` *deprecated*** pada `flutter_map 8.4.0` | API atribusi lama dijadwalkan dihapus dan diganti ke `SimpleAttributionLayer` yang mewajibkan parameter `builder`. | Menggantinya menjadi `SimpleAttributionLayer(alignment: Alignment.bottomLeft, builder: (_) => const Text('OpenStreetMap contributors'))` tanpa `const` di depan konstruktor. |
| **Pesan `Building with plugins requires symlink support`** di Windows | Plugin Windows Flutter memerlukan izin *symlink* dari sistem operasi. | Mengaktifkan **Developer Mode** di Windows 11 (`start ms-settings:developers`). |
| **Kompatibilitas pratinjau di Chrome (`geocoding` & `sqflite`)** | Package `geocoding` bermasalah pada platform web dan `sqflite` ditujukan untuk mobile. | Menggunakan endpoint REST Nominatim OpenStreetMap melalui package `http` (header `User-Agent` hanya diset pada non-web) serta fallback memori sementara berbasis `kIsWeb` khusus untuk pratinjau Chrome; build Android tetap memakai SQLite asli. |
| **Perubahan navigasi Firebase Console** | Menu `Build` lama tidak lagi muncul pada tampilan Firebase Console terbaru. | Mengakses Firestore melalui `Product categories > Databases & Storage > Firestore Database`. |
| **Peringatan `GoogleApiManager` / `Phenotype.API` pada log emulator** | Keterbatasan layanan Play Services pada system image emulator `API 37 (gphone16k)`. | Tidak menghambat fungsionalitas; `ProviderInstaller` otomatis beralih ke `AndroidOpenSSL` dan koneksi *real-time* Cloud Firestore tetap berjalan normal. |
| **Keamanan kredensial di repositori publik** | File `google-services.json` dan `.env` tidak boleh terunggah ke GitHub. | Memasukkan keduanya ke `.gitignore` dan memverifikasi dengan `git ls-files \| findstr /I "google-services .env"` agar output selalu kosong sebelum *push*. |
