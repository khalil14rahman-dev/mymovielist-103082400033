# MyMovieList

Aplikasi pencatatan film pribadi berbasis **Flutter** (`mymovielist_103082400033`) untuk mengelola daftar film yang sudah ditonton, memantau statistik tontonan, menyaring berdasarkan genre, mengedit data film, serta menangkap poster menggunakan kamera.

## Fitur Utama

* **Beranda & Statistik:** Menampilkan ringkasan statistik film (total film, rata-rata rating, dan genre teratas) serta daftar film terbaru.
* **Daftar Film & Filter Genre:** Menampilkan daftar film dengan filter chip genre (`All`, `Action`, `Drama`, `Comedy`, `Horror`, `Sci-Fi`, dan lainnya) serta navigasi cepat ke halaman detail (tap) atau edit (tekan lama / *long press*).
* **Dialog Tambah Film & Validasi:** Menambahkan film baru melalui dialog form lengkap dengan validasi input (judul wajib diisi, rating dalam rentang valid, tanggal tonton, genre, dan catatan) serta penanganan lifecycle controller yang aman saat simpan maupun batal.
* **Detail Film:** Menampilkan poster/placeholder, judul, chip genre berwarna, rating bintang, tanggal tonton, catatan, serta tombol aksi (`FAB`) untuk membuka kamera poster.
* **Edit Film:** Memperbarui data film yang sudah tersimpan dengan form yang sudah terisi nilai awal (*pre-filled*).
* **Kamera Poster & Pratinjau Bottom Sheet:** Membuka kamera dari halaman detail, mendukung ganti kamera (bila tersedia), menampilkan thumbnail hasil jepretan di pojok kanan atas, membuka `ModalBottomSheet` pratinjau foto dengan tombol **Close** dan **Gunakan Foto Ini**, lalu langsung menampilkan poster terpilih pada halaman detail.

## Tangkapan Layar Antarmuka

| Beranda & Statistik | Daftar Film & Filter | Dialog Form & Validasi |
| :---: | :---: | :---: |
| ![Beranda & Statistik](docs/screenshots/01_beranda_statistik_terbaru.png) | ![Daftar Film & Filter](docs/screenshots/02_daftar_film_filter.png) | ![Dialog Form & Validasi](docs/screenshots/03_dialog_form_validasi.png) |

| Detail Film | Edit Film | Kamera & Pratinjau Bottom Sheet |
| :---: | :---: | :---: |
| ![Detail Film](docs/screenshots/04_detail_film.png) | ![Edit Film](docs/screenshots/05_edit_film.png) | ![Kamera & Pratinjau Bottom Sheet](docs/screenshots/06_kamera_capture_sheet.png) |

## Catatan Pengujian & Kompatibilitas Lintas Platform

* **Pengujian Responsivitas (`360 x 640`):** Tata letak halaman, dialog form, bottom sheet, dan tombol aksi diuji pada viewport sempit (`360 x 640`) agar komponen tetap terbaca rapi.
* **Pengujian di Browser & Penyesuaian `PosterImage`:** Pengujian alur aplikasi dilakukan menggunakan Flutter Web (Chrome) pada lingkungan pengembangan desktop. Karena `Image.file` tidak didukung langsung pada Flutter Web (`!kIsWeb`), render poster dipusatkan melalui widget `PosterImage` (`lib/widgets/poster_image.dart`) yang memakai `Image.memory` (dengan data URI/base64) saat di Web serta mendukung `Image.file` pada target non-Web.

## Menjalankan Proyek

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```