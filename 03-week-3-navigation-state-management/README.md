# Week 3 - Navigation dan State Management

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |

## Ruang lingkup

Week 3 terdiri dari dua latihan Flutter:

1. `week3_navigation` — latihan multi-page navigation dengan GoRouter dan route
   parameter `/detail/:id`.
2. `week3_todo` — aplikasi ToDo dengan Riverpod, GoRouter, NavigationBar,
   provider turunan, detail tugas, dan halaman statistik asynchronous.

## Hasil utama

- Navigasi deklaratif dengan `GoRouter`.
- State immutable dengan Riverpod `Notifier`.
- Filter tugas belum selesai melalui provider turunan.
- `StatefulShellRoute.indexedStack` untuk tab ToDo dan Statistik.
- `AsyncNotifier` dan `AsyncValue` untuk state loading, error, dan success.
- Test unit dan widget pada project ToDo.

## Validasi yang terdokumentasi

| Project | Test | Status menurut laporan project |
|---|---|---|
| `week3_navigation` | Widget test halaman dan route dasar | Tersedia |
| `week3_todo` | Navigation, ToDo, statistik, provider, dan tile | Lulus menurut laporan |
| `week3_todo` | Test otomatis | 7 test tercatat lulus pada implementasi refactoring |

## Cara menjalankan

```text
cd week3_navigation
flutter pub get
flutter run
flutter test
```

Untuk aplikasi ToDo:

```text
cd week3_todo
flutter pub get
flutter run
flutter test
```

## Keterbatasan

State ToDo masih berada di memori dan tidak bertahan setelah aplikasi dimulai
ulang. Statistik menggunakan simulasi delay dan kegagalan acak; override test
dipakai agar jalur sukses dan error tetap deterministik.

## Dokumentasi rinci

Laporan teknis lengkap aplikasi ToDo tersedia di
[`week3_todo/README.md`](week3_todo/README.md). Project navigation memiliki
README bawaan Flutter di [`week3_navigation/README.md`](week3_navigation/README.md).
