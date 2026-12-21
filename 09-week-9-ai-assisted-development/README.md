# Week 9 - AI-Assisted Development (Vibe Coding)

**Nama:** Rani Miftahus Saadah
**NIM:** 244107020057
**Kelas:** TI_3F
**Mata Kuliah:** Pemrograman Mobile
**Fitur:** Search/filter judul catatan dan empty state

---

## 1. Tujuan Praktikum

Praktikum ini menggunakan AI sebagai alat bantu, bukan pengganti verifikasi developer. Targetnya adalah menerapkan alur **Prompt -> Generate -> Verify -> Test -> Refactor -> Explain**, mengenali halusinasi AI, menempatkan filter pada domain, dan membuktikan hasil dengan analysis, unit test, widget test, serta uji manual.

Referensi: [Codelab Week 9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html).

## 2. Konteks Project Awal

Project awal adalah **Clean Notes** dari Week 7/8 dengan feature-first Clean Architecture, entity `Note`, repository/datasource SQLite, Riverpod, GoRouter, serta operasi tambah, baca, hapus, dan sinkronisasi catatan.

### Batas perubahan

| Bagian | Keputusan |
|---|---|
| Fitur | Pencarian berdasarkan judul catatan |
| Perilaku | Case-insensitive, partial match, query kosong menampilkan semua |
| Empty state | Tampil ketika query tidak menghasilkan catatan |
| Filter | `lib/features/notes/domain/usecases/search_notes.dart` |
| Query state | `searchQueryProvider` di `lib/core/providers.dart` |
| UI | Search bar pada `AppBar.bottom` |
| Tidak diubah | Kontrak repository dan skema database |
| Dependency | Domain tidak mengimpor Flutter, Riverpod, atau SQLite |

Fitur dibuat kecil agar setiap usulan AI dapat dibaca, diverifikasi, dan diuji secara terisolasi.

## 3. Implementasi Akhir

Fitur akhir terdiri dari search bar real-time, pencarian case-insensitive, trimming whitespace, clear button, empty state, serta propagasi loading/error.

```text
TextField -> searchQueryProvider -> filteredNotesProvider
         -> SearchNotes.call() -> NotesPage
```

| File | Peran |
|---|---|
| `lib/features/notes/domain/usecases/search_notes.dart` | Filter murni berdasarkan judul |
| `lib/core/providers.dart` | Query provider dan derived provider |
| `lib/features/notes/presentation/pages/notes_page.dart` | Search bar dan empty state |
| `test/search_filter_test.dart` | Unit test perilaku filter |
| `test/widget_test.dart` | Widget test empty state |

`filteredNotesProvider` menggunakan `AsyncValue<List<Note>>`, sehingga loading dan error dari `noteListProvider` tidak berubah menjadi list kosong.

## 4. Workflow AI: Prompt -> Generate -> Verify -> Test -> Refactor -> Explain

### 4.1 Prompt

Prompt menggunakan formula lima slot: peran, konteks, tugas, batasan, dan output. Prompt lengkap dan output awal tersimpan di [`docs/ai-log.md`](docs/ai-log.md).

```text
Peran: senior Flutter dev.
Konteks: feature-first Clean Architecture, presentation -> domain <- data,
Riverpod, GoRouter, SQLite, dan entity Note(id, title, body, updatedAt, dirty).
Use case lain memakai record yang membawa data dan Failure.
Tugas: tambah search judul case-insensitive dan empty state.
Batas: jangan ubah repository/datasource; filter murni di domain; widget tidak
boleh memanggil SQLite; pertahankan loading/error.
Output: use case, provider, perubahan NotesPage, unit test, widget test,
dan cara verifikasi.
```

### 4.2 Generate

AI membuat draft `SearchNotes`, `searchQueryProvider`, `filteredNotesProvider`, search bar, dan test dasar. Draft tidak langsung diterima karena return type use case dan tipe derived provider perlu diverifikasi.

### 4.3 Verify

| Pemeriksaan | Bukti | Keputusan |
|---|---|---|
| Kontrak use case | Dibandingkan dengan `note_usecases.dart` | Record dengan `Failure` dipertahankan |
| Dependency domain | Import `search_notes.dart` | Hanya entity dan failure |
| Async state | Tipe `noteListProvider` dan `whenData` | Loading/error tetap tersedia |
| Filter | Test kosong, spasi, partial, case, tidak cocok | Lulus |
| Empty state | Widget test query `zzz` | Lulus |
| UI | Uji manual tiga query | Sesuai screenshot |

### 4.4 Test

Perintah yang dijalankan:

```text
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

Hasil aktual: `flutter analyze` **No issues found**, `flutter test` **All tests passed (26 tests)**, dan format check menghasilkan **0 perubahan**.

| File | Cakupan | Hasil |
|---|---|---:|
| `search_filter_test.dart` | Filter dan use case | 10 lulus |
| `clean_arch_test.dart` | Model, use case, repository in-memory, sync | 13 lulus |
| `widget_test.dart` | Entity dan empty state `NotesPage` | 3 lulus |
| **Total** |  | **26 lulus** |

### 4.5 Refactor

1. Filter ditempatkan di use case domain murni.
2. `SearchNotes.call()` diubah ke `({List<Note> results, Failure? failure})`.
3. Provider hasil diubah ke `Provider<AsyncValue<List<Note>>>` dengan `whenData`.
4. Search bar ditempatkan di `AppBar.bottom` dan tidak memanggil database.
5. Test dasar AI diperluas dengan whitespace, case, partial match, immutability, dan widget empty state.

### 4.6 Explain

Filter adalah aturan bisnis sehingga berada di domain. `trim()` dan `toLowerCase()` memenuhi perilaku query. `AsyncValue` dipertahankan karena loading, data kosong, dan error adalah keadaan berbeda. Empty state membedakan “tidak ada hasil pencarian” dari “belum ada catatan”.

## 5. Halusinasi AI dan Keputusan

### Temuan 1: return type use case

AI mengusulkan `List<Note> call(...)` langsung. Perbandingan dengan use case lain membuktikan project memakai record dengan `Failure?`; return list langsung memutus pola error handling.

**Keputusan:** algoritma filter diterima, tetapi return type ditolak dan direfactor ke record `results`/`failure`.

### Temuan 2: loading state

AI mengusulkan:

```dart
final notes = ref.watch(noteListProvider).value ?? [];
```

`noteListProvider` adalah `AsyncNotifierProvider`; ketika loading, `value` dapat null. Fallback list kosong menyembunyikan perbedaan loading dan data kosong.

**Keputusan:** provider ditulis ulang sebagai `Provider<AsyncValue<List<Note>>>` dengan `whenData`.

| Bagian | Keputusan | Alasan |
|---|---|---|
| Algoritma filter | Terima | Sesuai kebutuhan dan lulus test |
| Return `List<Note>` langsung | Tolak + refactor | Tidak konsisten dengan error handling |
| `searchQueryProvider` | Terima | Idiomatik Riverpod |
| `.value ?? []` | Tolak + tulis ulang | Menelan loading/error |
| Search bar dasar | Terima + refactor | Ditambah clear button dan AppBar.bottom |
| Test AI dasar | Terima sebagai awal + tambah | Cakupan awal belum cukup |

Detail prompt, output, bukti, dan keputusan: [`docs/ai-log.md`](docs/ai-log.md).

## 6. Uji Manual dan Screenshot

Uji dilakukan pada perangkat Redmi Note 10.

| Skenario | Langkah | Hasil | Bukti |
|---|---|---|---|
| Query kosong | Buka halaman tanpa mengetik | Semua catatan tampil; database kosong menampilkan pesan awal | [`01-empty-search.jpg`](Screenshots/01-empty-search.jpg) |
| Query cocok | Ketik `Clean` | Catatan yang cocok tampil dan clear button muncul | [`02-search-results.jpg`](Screenshots/02-search-results.jpg) |
| Query tidak cocok | Ketik `zzz` | Empty state menampilkan judul query | [`03-empty-state-query.jpg`](Screenshots/03-empty-state-query.jpg) |

Screenshot terminal pada folder `Screenshots/` dipertahankan sebagai arsip. Status terbaru yang menjadi acuan adalah hasil command pada bagian Test.

## 7. Cara Menjalankan

```text
cd 09-week-9-ai-assisted-development
flutter pub get
flutter run
flutter test
flutter analyze
dart format --output=none --set-exit-if-changed lib test
```

## 8. Refleksi

**Halusinasi dan pembuktian.** Ditemukan return type `List<Note>` yang tidak sesuai pola record project dan provider `.value ?? []` yang menyembunyikan loading. Keduanya dibuktikan dengan membandingkan use case/tipenya, kemudian direfactor dan diuji.

**Prompt paling membantu.** Prompt lima slot yang menyebut struktur folder, entity, dependency rule, kontrak error, dan larangan database call dari widget.

**Refactor utama.** Filter dipindahkan ke `SearchNotes` di domain dan derived provider dipertahankan sebagai `AsyncValue<List<Note>>`.

**Keputusan tersulit.** Menolak provider list biasa karena lebih pendek tetapi mengorbankan loading/error. Konsistensi arsitektur lebih penting daripada kode singkat.

**Pelajaran.** AI baik untuk boilerplate dan draft test, tetapi setiap API, kontrak layer, dan asumsi async harus diverifikasi dengan kode nyata serta test.

## 9. Kesimpulan

Fitur search judul catatan berhasil ditambahkan dengan case-insensitive, query kosong, partial match, clear button, dan empty state. Logika filter berada di domain dan status async tetap terjaga. Workflow AI, temuan halusinasi, keputusan terima/tolak, test, dan uji manual sudah terdokumentasi.

Verifikasi akhir: **`flutter analyze` bersih**, **26 test lulus**, format source/test bersih, dan tiga skenario manual memiliki screenshot.

## 10. Dokumentasi Pendukung

- [`docs/ai-log.md`](docs/ai-log.md) - prompt, output awal, verifikasi, halusinasi, keputusan, dan refleksi.
- [`docs/ai_challenge.md`](docs/ai_challenge.md) - ringkasan workflow codelab.
- [`Screenshots/`](Screenshots/) - bukti uji manual dan arsip output command.
