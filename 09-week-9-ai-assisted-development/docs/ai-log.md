# AI Log — Week 9: AI-Assisted Development

**Mahasiswa:** Rani Miftahus Saadah (244107020057)
**Tanggal:** 14 November 2026
**Fitur yang dibuat:** Search/filter judul catatan (case-insensitive) + empty state

---

## 1. Prompt Inti (Formula 5 Slot)

```
Peran: senior Flutter dev
Konteks: feature-first Clean Architecture (presentation→domain←data),
  Riverpod, GoRouter, SQLite. Package: flutter_riverpod ^2.6.1,
  go_router ^14.8.1, sqflite ^2.4.2.
  Struktur: lib/features/notes/{data,domain,presentation}/
  Domain entity: Note(id, title, body, updatedAt, dirty)
Tugas: tambah fitur search judul catatan + empty state khusus saat
  query tidak cocok. Filter case-insensitive, query kosong = tampil semua.
Batas: jangan ubah domain/repository/data layer. Filter murni di use case
  domain. Jangan panggil SQLite dari widget. Maks 80 baris per file baru.
Output: (1) SearchNotes use case di domain/usecases/search_notes.dart,
  (2) searchQueryProvider (StateProvider<String>) di providers.dart,
  (3) filteredNotesProvider (derived provider) di providers.dart,
  (4) update NotesPage dengan search bar di AppBar.bottom,
  (5) 4 test case di test/search_filter_test.dart
```

---

## 2. Output AI Mentah (Ringkasan)

> *Dihasilkan dengan Claude Sonnet 4.5, 14 November 2026*

**File yang diusulkan AI:**

```dart
// search_notes.dart (usulan AI)
class SearchNotes {
  List<Note> call(List<Note> notes, String query) {  // ← HALUSINASI: return type salah
    if (query.isEmpty) return notes;
    return notes.where((n) =>
      n.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}
```

```dart
// providers.dart — tambahan (usulan AI)
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredNotesProvider = Provider<List<Note>>((ref) {  // ← HALUSINASI: harus AsyncValue
  final notes = ref.watch(noteListProvider).value ?? [];
  final query = ref.watch(searchQueryProvider);
  return SearchNotes().call(notes, query);
});
```

```dart
// notes_page.dart search bar (usulan AI)
TextField(
  onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
  decoration: InputDecoration(hintText: 'Cari...'),
)
```

---

## 3. Halusinasi yang Ditemukan

### Halusinasi #1 — `SearchNotes.call()` return type tidak konsisten

**Klaim AI:** `SearchNotes.call()` mengembalikan `List<Note>` langsung
**Bukti grep:**
```
grep -n "failure" lib/features/notes/domain/usecases/note_usecases.dart
→ semua use case lain return record ({results, failure}) mengikuti pola arsitektur
```
**Dampak:** Jika diterima mentah, `SearchNotes` melanggar konsistensi pola use case project dan tidak bisa meneruskan error ke UI.
**Keputusan:** **TOLAK** — refactor return type ke `({List<Note> results, Failure? failure})` agar konsisten dengan use case lain.

### Halusinasi #2 — `filteredNotesProvider` bertipe `Provider<List<Note>>`

**Klaim AI:** Provider bisa langsung return `List<Note>` dengan `noteListProvider.value ?? []`
**Bukti:** `noteListProvider` adalah `AsyncNotifierProvider` — saat loading, `.value` adalah `null` dan list kosong menyembunyikan loading state dari UI.
**Dampak:** UI tidak bisa bedakan "loading" vs "kosong" → spinner tidak muncul saat data pertama dimuat.
**Keputusan:** **TOLAK** — ubah ke `Provider<AsyncValue<List<Note>>>` agar loading/error/data tetap terpropagasi dengan benar.

---

## 4. Tabel Keputusan per File

| File | Usulan AI | Keputusan | Alasan |
|---|---|---|---|
| `domain/usecases/search_notes.dart` | Return `List<Note>` langsung | **TERIMA + REFACTOR** | Logika filter benar, tapi return type diubah ke record `({results, failure})` agar konsisten dengan pola use case lain |
| `core/providers.dart` — `searchQueryProvider` | `StateProvider<String>` | **TERIMA** | Benar dan idiomatik Riverpod |
| `core/providers.dart` — `filteredNotesProvider` | `Provider<List<Note>>` pakai `.value ?? []` | **TOLAK + TULIS ULANG** | Menyembunyikan loading/error state. Ditulis ulang ke `Provider<AsyncValue<List<Note>>>` via `whenData` |
| `presentation/pages/notes_page.dart` — search bar | `TextField` di body | **TERIMA + REFACTOR** | Dipindah ke `AppBar.bottom` (PreferredSize) agar tetap visible saat scroll, tambah clear button dan filled style |
| `test/search_filter_test.dart` | 2 test case | **TERIMA + TAMBAH** | Test AI hanya cover cocok + tidak cocok. Ditambah: query kosong, case-insensitive, partial match, list kosong, immutability (total 9 test) |

---

## 5. Verifikasi Akhir

```
flutter analyze   → 0 issues
flutter test      → semua test hijau
uji manual        → query kosong ✅, cocok ✅, tidak cocok (empty state) ✅
```

---

## 6. Refleksi

- **Halusinasi paling berbahaya:** `Provider<List<Note>>` yang menelan loading state — sulit dideteksi tanpa memahami Riverpod `AsyncValue`.
- **Prompt yang paling membantu:** Menyebut return type use case lain di konteks membuat AI paham pola, meski tetap salah pada provider.
- **Refactor utama:** `filteredNotesProvider` — tulis ulang sepenuhnya karena desain salah, bukan hanya style.
- **Pelajaran:** AI kuat di boilerplate dan logika filter murni, tapi lemah di pemahaman async state management yang spesifik framework.
