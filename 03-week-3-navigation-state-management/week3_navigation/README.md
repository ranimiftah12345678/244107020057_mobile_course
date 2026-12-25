# Week 3A - Navigation dengan GoRouter

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Mata kuliah | Pemrograman Mobile |
| Project | `week3_navigation` |

## Tujuan dan hasil

Project ini merupakan latihan awal navigasi Flutter menggunakan `GoRouter`.
Aplikasi memiliki halaman Home yang menampilkan daftar item dan halaman Detail
yang dibuka melalui route `/detail/:id`.

## Implementasi

- `MaterialApp.router` dengan konfigurasi GoRouter.
- Navigasi dari item ke halaman detail menggunakan path parameter.
- Akses route detail secara langsung pada Flutter Web.
- Tombol kembali dari halaman detail ke Home.

## Pengujian

| Pemeriksaan | Status |
|---|---|
| Widget test | Tersedia di `test/widget_test.dart` |
| Route detail | Terdokumentasi melalui screenshot dan laporan Week 3 |
| `flutter analyze` terbaru | Belum diverifikasi ulang |
| `flutter test` terbaru | Belum diverifikasi ulang |

## Cara menjalankan

```text
flutter pub get
flutter run
flutter test
```

## Kesimpulan

Project `week3_navigation` memperkenalkan routing deklaratif dan path parameter
sebagai dasar navigasi multi-halaman pada Flutter.
