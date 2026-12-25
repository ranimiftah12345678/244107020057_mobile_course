# Week 9 - AI-Assisted Development

> **Fitur utama:** pencarian judul catatan dengan empty state.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |
| Project | Clean Notes |

## Status Pengerjaan

| Pemeriksaan | Hasil |
|---|---|
| Static analysis | PASS - No issues found |
| Automated test | PASS - 26 tests passed |
| Format source dan test | PASS - 0 files changed |
| Uji manual | PASS - 3 skenario dengan screenshot |

---

## 1. Tujuan

Praktikum ini menerapkan alur:

```text
Prompt -> Generate -> Verify -> Test -> Refactor -> Explain
```

Tujuan praktikum:

- membuat search judul catatan secara real-time;
- memverifikasi output AI terhadap kode project;
- menemukan dan memperbaiki usulan AI yang tidak tepat;
- menguji fitur dengan unit test, widget test, dan uji manual.

Referensi: [Codelab Week 9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html).

## 2. Konteks Project Awal

Project awal adalah aplikasi **Clean Notes** dari Week 7/8 dengan feature-first Clean Architecture, entity `Note`, repository SQLite, Riverpod, GoRouter, serta operasi tambah, baca, hapus, dan sinkronisasi catatan.

### Batas perubahan

| Bagian | Keputusan |
|---|---|
| Search berdasarkan | Judul catatan |
| Pencocokan | Case-insensitive dan partial match |
| Query kosong | Menampilkan semua catatan |
| Query tidak cocok | Menampilkan empty state |
| Layer filter | Domain use case |
| Database call dari UI | Tidak diperbolehkan |
| Kontrak repository | Tidak diubah |

## 3. Implementasi

Fitur yang dibuat:

1. search bar real-time pada `AppBar.bottom`;
2. filter judul dengan `trim()` dan `toLowerCase()`;
3. clear button ketika query tidak kosong;
4. empty state untuk query yang tidak menghasilkan catatan;
5. loading dan error tetap diteruskan melalui `AsyncValue`.

### Alur data

```text
TextField
    -> searchQueryProvider
    -> filteredNotesProvider
    -> SearchNotes.call()
    -> NotesPage
```

### File utama

| File | Fungsi |
|---|---|
| `lib/core/providers.dart` | Query state dan provider hasil filter |
| `lib/features/notes/domain/usecases/search_notes.dart` | Logika filter murni |
| `lib/features/notes/presentation/pages/notes_page.dart` | Search bar dan empty state |
| `test/search_filter_test.dart` | Unit test search dan filter |
| `test/widget_test.dart` | Widget test empty state |

## 4. Workflow AI

### 4.1 Prompt

Prompt menggunakan formula lima slot: peran, konteks, tugas, batasan, dan output. Prompt lengkap tersimpan di [`docs/ai-log.md`](docs/ai-log.md).

```text
Peran: senior Flutter developer.
Konteks: feature-first Clean Architecture, presentation -> domain <- data,
Riverpod, GoRouter, SQLite, dan entity Note. Use case lain menggunakan
record yang membawa data dan Failure.
Tugas: tambah search judul case-insensitive dan empty state.
Batasan: jangan ubah repository atau datasource; filter di domain; widget tidak
boleh memanggil SQLite; pertahankan loading dan error state.
Output: use case, provider, perubahan NotesPage, unit test, widget test,
dan langkah verifikasi.
```

### 4.2 Generate

AI menghasilkan draft `SearchNotes`, `searchQueryProvider`, `filteredNotesProvider`, search bar, dan test dasar. Draft tidak langsung diterima karena harus dibandingkan dengan kontrak project dan diuji.

### 4.3 Verify

| Pemeriksaan | Bukti | Hasil |
|---|---|---|
| Dependency domain | Import `search_notes.dart` | Tidak ada import Flutter atau database |
| Kontrak use case | Dibandingkan dengan use case lain | Pola `Failure` dipertahankan |
| Async state | Periksa `noteListProvider` dan `whenData` | Loading dan error tetap tersedia |
| Filter | Unit test untuk semua variasi query | Lulus |
| Empty state | Widget test dengan query `zzz` | Lulus |

### 4.4 Refactor

1. Filter dipindahkan ke domain use case.
2. Return type `SearchNotes.call()` disesuaikan dengan pola `Failure` project.
3. Provider hasil menggunakan `AsyncValue<List<Note>>` dan `whenData`.
4. Search bar ditempatkan di `AppBar.bottom` dan tidak memanggil database.
5. Test ditambah untuk whitespace, case, partial match, immutability, dan empty state.

### 4.5 Explain

Filter adalah aturan aplikasi sehingga berada di domain. `AsyncValue` dipertahankan karena loading, data kosong, dan error adalah kondisi yang berbeda. UI hanya mengubah query dan menampilkan state dari provider.

## 5. Halusinasi AI dan Keputusan

### Temuan 1 - Return type use case

AI mengusulkan `SearchNotes.call()` mengembalikan `List<Note>` langsung. Setelah dibandingkan dengan use case lain, project menggunakan record yang membawa data dan `Failure?`.

**Keputusan:** algoritma filter diterima, tetapi return type direfactor menjadi:

```dart
({List<Note> results, Failure? failure})
```

### Temuan 2 - Loading state

AI mengusulkan:

```dart
final notes = ref.watch(noteListProvider).value ?? [];
```

Saat provider masih loading, `value` dapat bernilai null. Fallback `[]` menyamarkan loading sebagai data kosong dan dapat menghilangkan error state.

**Keputusan:** usulan ditolak. Provider akhir menggunakan `AsyncValue<List<Note>>` dan `whenData`.

Detail output awal, bukti, akar masalah, dan keputusan terdapat di [`docs/ai-log.md`](docs/ai-log.md).

## 6. Pengujian Otomatis

Perintah:

```text
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

Hasil:

| File | Cakupan | Jumlah |
|---|---|---:|
| `search_filter_test.dart` | Filter dan use case | 10 |
| `clean_arch_test.dart` | Model, repository, dan sync | 13 |
| `widget_test.dart` | Entity dan empty state | 3 |
| **Total** |  | **26 lulus** |

## 7. Uji Manual dan Screenshot

Uji dilakukan pada aplikasi Clean Notes di perangkat Redmi Note 10.

### 7.1 Query kosong

Halaman dibuka tanpa mengetik query. Kondisi awal aplikasi tampil.

![Query kosong](Screenshots/01-empty-search.jpg)

*Gambar 1. Halaman awal dengan search bar kosong.*

### 7.2 Query cocok

Query `Clean` menampilkan catatan yang cocok dan clear button.

![Query cocok](Screenshots/02-search-results.jpg)

*Gambar 2. Hasil pencarian dengan query Clean.*

### 7.3 Query tidak cocok

Query `zzz` menampilkan empty state dengan query yang sedang digunakan.

![Query tidak cocok](Screenshots/03-empty-state-query.jpg)

*Gambar 3. Empty state ketika tidak ada judul yang cocok.*

## 8. Cara Menjalankan

```text
cd 09-week-9-ai-assisted-development
flutter pub get
flutter run
```

Verifikasi:

```text
flutter test
flutter analyze
dart format --output=none --set-exit-if-changed lib test
```

## 9. Refleksi

### Halusinasi yang ditemukan

Ditemukan return type use case yang tidak sesuai pola `Failure` dan provider list biasa yang menghilangkan loading state. Keduanya dibuktikan dengan membaca kontrak kode project dan diperbaiki sebelum final.

### Prompt yang paling membantu

Prompt dengan konteks folder, entity, dependency rule, kontrak error, dan batasan database call dari widget paling membantu.

### Refactor utama

Filter dipindahkan ke domain use case dan provider hasil dipertahankan sebagai `AsyncValue<List<Note>>`.

### Keputusan tersulit

Provider `List<Note>` ditolak walaupun lebih pendek karena dapat menyembunyikan loading dan error. Konsistensi state lebih penting daripada kode singkat.

## 10. Kesimpulan

Fitur search judul catatan berhasil dibuat dengan case-insensitive search, partial match, query kosong, clear button, dan empty state. Logika filter berada di domain dan status async tetap terjaga.

Hasil akhir: `flutter analyze` bersih, 26 test lulus, format source bersih, dan tiga skenario uji manual terdokumentasi dengan screenshot.

## Dokumentasi Pendukung

- [`docs/ai-log.md`](docs/ai-log.md) - prompt, output awal, bukti verifikasi, keputusan, dan refleksi.
- [`docs/ai_challenge.md`](docs/ai_challenge.md) - ringkasan workflow AI.
- [`Screenshots/`](Screenshots/) - bukti uji manual dan output command.

## Status Laporan

| Pemeriksaan | Status | Catatan |
|---|---|---|
| Search judul case-insensitive/partial | Selesai | Filter berada di domain use case |
| Empty state dan clear button | Selesai | Widget test dan uji manual terdokumentasi |
| Verifikasi output AI | Selesai | Return type dan loading state diperbaiki |
| `flutter analyze` | PASS menurut laporan | No issues found |
| `flutter test` | PASS menurut laporan | 26 test lulus |
| Uji manual | PASS menurut laporan | Tiga skenario dengan screenshot |
