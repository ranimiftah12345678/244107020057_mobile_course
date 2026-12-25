# Skenario Pengujian

Dokumen ini mendefinisikan perilaku yang diuji pada Clean Notes Week 12. Status
`PASS` berarti skenario dijalankan melalui `flutter test`; status integration
dibedakan karena membutuhkan device atau emulator.

## Unit test

| ID | Skenario | Ekspektasi | Status |
|---|---|---|---|
| U-01 | `AddNote` menerima judul berisi teks | Repository dipanggil dan note dikembalikan | PASS |
| U-02 | Judul kosong | `ValidationFailure`, repository tidak dipanggil | PASS |
| U-03 | Judul hanya spasi | `ValidationFailure`, repository tidak dipanggil | PASS |
| U-04 | Repository gagal menyimpan | `LocalFailure` diteruskan ke caller | PASS |

Implementasi: `test/week12_unit_test.dart`. Regression unit test tambahan pada
`test/clean_arch_test.dart` mencakup konversi model, use case, repository SQLite
in-memory, cache invalidation, delete, dirty count, dan sync.

## Widget test

| ID | Skenario | Ekspektasi | Status |
|---|---|---|---|
| W-01 | Pencarian tidak menemukan note | Empty state menampilkan query | PASS |
| W-02 | Menekan tombol tambah dan simpan | Judul note tampil di daftar | PASS |
| W-03 | Pemuatan notes gagal | Error message dan tombol `Coba lagi` tampil | PASS |

Implementasi: `test/widget_test.dart`. Interaksi form menggunakan `Key` pada
tombol dan field, sehingga test tidak bergantung pada posisi widget.

## Integration test

`integration_test/app_test.dart` menyediakan pengujian alur utama dengan urutan:

```text
render NotesPage
→ tap add-note-button
→ isi note-title-field dan note-body-field
→ tap save-note-button
→ verifikasi judul dan tanggal tampil di daftar
```

| ID | Skenario | Status |
|---|---|---|
| I-01 | Render halaman, buka dialog, isi judul dan isi, simpan, lalu verifikasi judul dan tanggal | Tersedia; belum dieksekusi pada device |

Notifier integration memakai fake state yang dikendalikan test. Skenario ini
memvalidasi interaksi antar widget, provider, dialog, dan list, tetapi tidak
dimaksudkan untuk menggantikan pengujian SQLite device atau API remote.

## Golden test

`test/capture_screenshots_test.dart` memeriksa dua baseline visual pada surface
393 x 852 dengan `matchesGoldenFile`:

- `screenshots/before-profile.png`: daftar dengan beberapa catatan dirty dan
  status sinkronisasi.
- `screenshots/after-profile.png`: daftar setelah runtime dengan satu catatan.
