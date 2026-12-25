# Performance Findings

## Scope dan skenario

Project yang dianalisis adalah Clean Notes dari Week 10. Skenario pemeriksaan:

1. membuka halaman daftar;
2. memuat daftar notes dan scroll beberapa layar;
3. mengetik query pencarian;
4. membuka detail lalu kembali;
5. menjalankan sync.

## Temuan sebelum optimasi

| ID | Temuan | Dampak yang diharapkan | Bukti kode |
|---|---|---|---|
| P-01 | `NotesPage` adalah satu `ConsumerWidget` yang mendengarkan list, dirty count, sync state, dan query sekaligus. | Perubahan query atau sync berpotensi membangun ulang subtree yang tidak berubah. | Baseline `lib/features/notes/presentation/pages/notes_page.dart` Week 10. |
| P-02 | Repository selalu menjalankan query SQLite pada setiap `fetchNotes()`. | I/O dan parsing model berulang saat navigasi atau invalidasi UI. | Baseline `NoteRepositoryImpl.fetchNotes()`. |
| P-03 | Banyak widget statis berada langsung di build method halaman besar. | Area rebuild lebih luas dan optimasi `const` sulit diterapkan secara lokal. | App bar, search field, empty state, dialog, dan tile sebelumnya berada pada page yang sama. |

## Pemeriksaan tambahan

- Daftar sudah menggunakan `ListView.separated` dengan `itemBuilder`, sehingga
  lazy construction sudah tersedia.
- Tidak ada `Image.network` atau feed gambar pada fitur Clean Notes, sehingga
  optimasi decode/cache gambar tidak relevan untuk baseline ini.
- `TextEditingController` pada detail page dan dialog sudah di-dispose.

## Optimasi yang diterapkan

### O-01 — Ekstraksi widget dan const

`NotesPage` menjadi shell stateless. `_AiAssistantButton`, `_SearchField`,
`_NotesList`, `_EmptyNotesState`, `_AddNoteDialog`, dan `_NoteTile` memiliki
batas rebuild sendiri. Widget statis memakai constructor `const` bila tidak
membutuhkan context atau state.

### O-02 — Provider subscription lebih sempit

Consumer dipisahkan berdasarkan state yang dibutuhkan. `_SyncStatusButton`
menggunakan `syncProvider.select((state) => state.isLoading)`, sehingga perubahan
field lain pada `AsyncValue` tidak menjadi alasan rebuild tombol. Search field
hanya mendengarkan `searchQueryProvider`; list hanya mendengarkan filtered notes
dan query untuk empty state.

### O-03 — Repository cache dengan invalidasi

`NoteRepositoryImpl` menyimpan hasil query sebagai `List<Note>.unmodifiable`.
Pembacaan berikutnya langsung mengembalikan referensi cache. Cache dihapus
setelah `addNote`, `updateNote`, `deleteNote`, `markAllSynced`, dan `close`.

## Verifikasi otomatis

- Test `fetchNotes kedua memakai cache dan mutasi menginvalidasi cache`
  memeriksa referensi list yang sama pada cache hit dan referensi baru setelah
  mutasi.
- `capture_screenshots_test.dart` merender halaman yang sama pada surface
  393 x 852 dan menghasilkan `before-profile.png` serta `after-profile.png`.
- Test widget existing untuk empty state tetap lulus setelah ekstraksi widget.
- Semua regression test Week 10 tetap dipertahankan.
