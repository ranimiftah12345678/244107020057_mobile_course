# Week 9 â€” AI-Assisted Development (Vibe Coding)

**Mahasiswa:** Rani Miftahus Saadah
**NIM:** 244107020057
**Kelas:** TI_3F
**Mata Kuliah:** Pemrograman Mobile

---

## Deskripsi Fitur

Penambahan fitur **search/filter judul catatan** (case-insensitive) ke project Week 7 (Clean Notes) menggunakan AI-assisted development workflow.

**Fitur yang ditambah:**
- Search bar di AppBar dengan pill shape + clear button
- Filter real-time saat user mengetik (Riverpod `StateProvider`)
- Empty state khusus saat query tidak cocok ("Tidak ada catatan dengan judulâ€¦")
- Query kosong menampilkan semua catatan

---

## Arsitektur

```
presentation/pages/notes_page.dart   â† search bar + empty state
      â†“ watch
core/providers.dart
  searchQueryProvider (StateProvider<String>)
  filteredNotesProvider (Provider<AsyncValue<List<Note>>>)
      â†“ call
domain/usecases/search_notes.dart    â† SearchNotes use case + filterNotes()
      â†“ pure Dart, no Flutter/SQLite
domain/entities/note.dart            â† tidak berubah
data/repositories/                   â† tidak berubah
```

**Dependency rule terjaga:** `search_notes.dart` hanya import `Note` entity dan `Failure` dari core â€” bebas dari Flutter, Riverpod, SQLite.

---

## Stack Teknologi

| Layer | Teknologi |
|-------|-----------|
| UI | Flutter + Material 3 |
| State | Riverpod 2.6 (`AsyncNotifier`, `Provider`, `StateProvider`) |
| Routing | GoRouter 14 |
| Storage | SQLite via sqflite 2.4 |
| Testing | flutter_test + sqflite_common_ffi |

---

## Prompt AI yang Digunakan

```
Peran: senior Flutter dev
Konteks: feature-first Clean Architecture (presentationâ†’domainâ†data),
  Riverpod, GoRouter, SQLite. Package: flutter_riverpod ^2.6.1,
  go_router ^14.8.1, sqflite ^2.4.2.
  Struktur: lib/features/notes/{data,domain,presentation}/
  Domain entity: Note(id, title, body, updatedAt, dirty)
Tugas: tambah fitur search judul catatan + empty state khusus saat
  query tidak cocok. Filter case-insensitive, query kosong = tampil semua.
Batas: jangan ubah domain/repository/data layer. Filter murni di use case
  domain. Jangan panggil SQLite dari widget. Maks 80 baris per file baru.
Output: SearchNotes use case, searchQueryProvider, filteredNotesProvider,
  update NotesPage, 4 test case
```

Lihat detail prompt, output AI, dan tabel keputusan di [`docs/ai-log.md`](docs/ai-log.md).

---

## Halusinasi AI yang Ditemukan

| # | Halusinasi | Bukti | Dampak |
|---|---|---|---|
| 1 | `SearchNotes.call()` return `List<Note>` langsung (tidak pakai record) | Grep use case lain â†’ semua pakai `({results, failure})` | Inkonsistensi arsitektur, error tidak bisa diteruskan ke UI |
| 2 | `filteredNotesProvider` bertipe `Provider<List<Note>>` pakai `.value ?? []` | `noteListProvider` adalah `AsyncValue` â€” `.value` null saat loading | Loading state tersembunyi, spinner tidak muncul |

---

## Cara Menjalankan

```bash
cd 09-week-9-ai-assisted-development
flutter pub get
flutter run

# Test
flutter test
flutter analyze
```

---

## Hasil Mesin

| `flutter analyze` | `flutter test` |
|---|---|
| ![analyze](Screenshots/04-flutter-analyze.png) | ![test](Screenshots/05-flutter-test.png) |

---

## Screenshot Aplikasi (Perangkat Redmi Note 10)

| Search kosong (semua tampil) | Hasil cocok | Empty state (tidak cocok) |
|---|---|---|
| ![empty-search](Screenshots/01-empty-search.jpg) | ![results](Screenshots/02-search-results.jpg) | ![no-results](Screenshots/03-empty-state-query.jpg) |

---

## Pengujian

### `test/search_filter_test.dart` â€” 9 test case

| Test | Hasil |
|------|-------|
| query kosong â†’ semua catatan | âœ… Lulus |
| query spasi saja â†’ semua catatan | âœ… Lulus |
| query cocok satu judul â†’ 1 catatan | âœ… Lulus |
| filter abaikan huruf besar/kecil â†’ 2 catatan "flutter" | âœ… Lulus |
| query tidak cocok â†’ list kosong | âœ… Lulus |
| query partial â†’ 2 catatan cocok "Bela" | âœ… Lulus |
| SearchNotes use case query valid â†’ failure null | âœ… Lulus |
| SearchNotes use case query kosong â†’ semua, failure null | âœ… Lulus |
| SearchNotes tidak mengubah list asli | âœ… Lulus |

---

## Dokumentasi AI

- [`docs/ai-log.md`](docs/ai-log.md) â€” prompt 5 slot, output AI mentah, 2 halusinasi ditemukan + bukti, tabel keputusan per file
