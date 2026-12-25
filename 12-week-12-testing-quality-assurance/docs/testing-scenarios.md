# Testing Scenarios

## Unit test

| Skenario | Ekspektasi |
|---|---|
| `AddNote` menerima judul berisi teks | Repository dipanggil dan note dikembalikan |
| Judul kosong | `ValidationFailure`, repository tidak dipanggil |
| Judul hanya spasi | `ValidationFailure`, repository tidak dipanggil |
| Repository gagal menyimpan | `LocalFailure` diteruskan ke caller |

## Widget test

| Skenario | Ekspektasi |
|---|---|
| Pencarian tidak menemukan note | Empty state menampilkan query |
| Menekan tombol tambah dan simpan | Judul note tampil di daftar |
| Pemuatan database gagal | Error message dan tombol `Coba lagi` tampil |

## Integration test

`integration_test/app_test.dart` menguji alur utama dengan urutan:

```text
render NotesPage
→ tap add-note-button
→ isi note-title-field dan note-body-field
→ tap save-note-button
→ verifikasi judul dan tanggal tampil di daftar
```

Notifier integration memakai fake state yang dikendalikan test. Ini tetap
menguji interaksi antar widget, provider, dialog, dan list tanpa bergantung pada
SQLite device atau API remote.
