# Week 11 - Optimasi Performa

> **Project:** Clean Notes | **Materi:** Profiling CPU/memori, widget rebuild,
> lazy list, dan caching repository.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |

## Ringkasan hasil

Week 11 memakai source Clean Notes dari Week 10 dan menerapkan tiga optimasi
yang dapat diverifikasi melalui kode dan test:

1. **Ekstraksi widget dan `const`** — `NotesPage` menjadi shell; search field,
   sync action, empty state, dialog, dan note tile dipisahkan ke widget kecil.
2. **Riverpod consumer yang lebih sempit** — `_SearchField`, `_NotesList`, dan
   `_SyncStatusButton` hanya subscribe ke provider yang dibutuhkan. Tombol sync
   memakai `select` untuk mendengarkan `isLoading` saja.
3. **Cache read-through repository** — hasil `fetchNotes()` disimpan sebagai
   immutable list dan dipakai ulang sampai add, update, delete, sync, atau close.

`ListView.separated` tetap lazy karena item dibangun melalui `itemBuilder`.
Tidak ada gambar network pada fitur ini, sehingga optimasi gambar tidak
dipaksakan sebagai perubahan yang tidak relevan.

## Validasi

```text
flutter pub get
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

Hasil:

- `flutter analyze`: **PASS — No issues found**.
- `flutter test`: **PASS — 32 tests passed**.
- Formatter: seluruh file Dart sudah diformat setelah pemeriksaan awal
  menemukan enam file hasil salin yang belum terformat.

Detail temuan dan metodologi ada di:

- [`docs/performance-findings.md`](docs/performance-findings.md)
- [`docs/performance-report.md`](docs/performance-report.md)
- [`docs/profiling-guide.md`](docs/profiling-guide.md)

## Menjalankan aplikasi

```text
flutter pub get
flutter run
```

Untuk profiling gunakan `flutter run --profile` pada device/emulator yang
memiliki platform project. Skenario pengukuran dan batasan environment dicatat
di laporan. Artefak visual berada di [`screenshots/`](screenshots/).

## Struktur

```text
lib/         source Clean Notes Week 11
test/        unit, widget, repository, dan AI regression tests
docs/        temuan, laporan, dan panduan profiling
screenshots/ bukti visual before/after
```
