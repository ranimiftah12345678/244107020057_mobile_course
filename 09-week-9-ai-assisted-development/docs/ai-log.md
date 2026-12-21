# AI Log - Week 9: AI-Assisted Development

**Mahasiswa:** Rani Miftahus Saadah (244107020057)
**Fitur:** Search/filter judul catatan case-insensitive dan empty state
**Project awal:** Clean Notes Week 7/8

Dokumen ini mencatat proses AI sebagai generator usulan. Kode akhir tetap ditentukan, diverifikasi, dan diuji oleh developer.

---

## 1. Konteks Project

Project menggunakan feature-first Clean Architecture:

```text
presentation -> domain <- data
```

Teknologi yang relevan adalah Flutter, Riverpod, GoRouter, SQLite, dan `flutter_test`. Entity domain yang digunakan adalah `Note(id, title, body, updatedAt, dirty)`. `noteListProvider` menghasilkan `AsyncValue<List<Note>>`, sedangkan use case lain mengembalikan record yang dapat membawa data dan `Failure?`.

Batasan yang diberikan kepada AI:

- hanya menambah fitur search judul dan empty state;
- tidak mengubah kontrak repository atau datasource;
- filter harus berada di domain dan bebas dari Flutter/Riverpod/SQLite;
- widget tidak boleh memanggil database;
- loading dan error dari provider async harus tetap diteruskan;
- sertakan unit test, widget test, dan langkah verifikasi.

Tidak ada token, password, API key, atau secret yang diberikan kepada AI.

---

## 2. Prompt Inti - Formula 5 Slot

### Peran

```text
Bertindak sebagai senior Flutter developer yang memahami Clean Architecture,
Riverpod, dan pengujian Dart.
```

### Konteks

```text
Project memakai feature-first Clean Architecture dengan alur
presentation -> domain <- data, Riverpod, GoRouter, dan SQLite. Struktur
fitur notes berada di lib/features/notes/{data,domain,presentation}.
Entity Note memiliki id, title, body, updatedAt, dan dirty. Use case lain
mengembalikan record yang membawa data dan Failure?. noteListProvider adalah
AsyncValue<List<Note>>.
```

### Tugas

```text
Tambahkan pencarian berdasarkan judul catatan dan empty state ketika query
tidak menghasilkan catatan. Pencarian harus case-insensitive, mendukung
partial match, dan query kosong/spasi harus menampilkan semua catatan.
```

### Batasan

```text
Jangan mengubah kontrak repository atau datasource. Letakkan filter sebagai
use case domain murni. Jangan panggil SQLite dari widget. Pertahankan state
loading/error. Jangan menambahkan package baru.
```

### Output

```text
Berikan SearchNotes di domain/usecases/search_notes.dart, provider query dan
derived provider, perubahan NotesPage, unit test, widget test empty state, dan
langkah menjalankan analyze/test. Jelaskan asumsi yang digunakan.
```

Prompt tersebut kemudian disatukan menjadi satu prompt kerja. Struktur lima slot ini membantu AI memahami batas project, tetapi tidak menghilangkan kebutuhan untuk memeriksa hasilnya.

---

## 3. Output AI Awal

AI menghasilkan draft untuk use case, provider, search bar, dan test. Potongan penting dari output awal:

```dart
class SearchNotes {
  List<Note> call(List<Note> notes, String query) {
    if (query.isEmpty) return notes;
    return notes.where((note) =>
      note.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}
```

```dart
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredNotesProvider = Provider<List<Note>>((ref) {
  final notes = ref.watch(noteListProvider).value ?? [];
  final query = ref.watch(searchQueryProvider);
  return SearchNotes().call(notes, query);
});
```

```dart
TextField(
  onChanged: (value) =>
      ref.read(searchQueryProvider.notifier).state = value,
  decoration: const InputDecoration(hintText: 'Cari...'),
)
```

Output ini berguna sebagai draft, tetapi dua bagian pertama tidak langsung diterima. `searchQueryProvider` dan ide dasar `TextField` diterima lalu disesuaikan dengan struktur file serta tampilan aplikasi.

---

## 4. Verify - Pemeriksaan dan Bukti

### 4.1 Halusinasi #1: return type use case

**Klaim AI:** `SearchNotes.call()` dapat mengembalikan `List<Note>` langsung.

**Cara membuktikan:** membaca `lib/features/notes/domain/usecases/note_usecases.dart` dan membandingkan kontrak `GetNotes`, `AddNote`, `DeleteNote`, serta `SyncNotes`. Use case project menggunakan record dengan data dan `Failure?`.

**Akar masalah:** AI menggeneralisasi fungsi filter murni dan tidak mengikuti pola error handling yang sudah ada di project.

**Dampak jika diterima:** kontrak use case menjadi tidak konsisten dan UI tidak memiliki jalur error yang sama dengan use case lain.

**Keputusan:** **tolak bentuk return mentah, terima algoritma filter, lalu refactor** menjadi:

```dart
({List<Note> results, Failure? failure}) call(List<Note> notes, String query)
```

### 4.2 Halusinasi #2: loading state hilang

**Klaim AI:** `noteListProvider.value ?? []` dapat dipakai untuk membuat provider `List<Note>`.

**Cara membuktikan:** memeriksa deklarasi `noteListProvider` di `lib/core/providers.dart`. Provider tersebut mengembalikan `AsyncValue<List<Note>>`. Ketika loading, `.value` belum tersedia sehingga fallback `[]` menyamarkan loading sebagai data kosong.

**Akar masalah:** AI memperlakukan state async sebagai list biasa dan tidak mempertimbangkan tiga keadaan data: loading, data, dan error.

**Dampak jika diterima:** spinner/loading dan error dapat hilang dari UI.

**Keputusan:** **tolak dan tulis ulang** menjadi `Provider<AsyncValue<List<Note>>>` dengan `notesAsync.whenData(...)`.

### 4.3 Pemeriksaan dependency

`search_notes.dart` hanya bergantung pada entity `Note` dan `Failure`. Tidak ada import Flutter, Riverpod, SQLite, atau layer presentation. Dengan demikian aturan dependency domain tetap terjaga.

---

## 5. Test, Refactor, dan Hasil

### Test awal dan perluasan

Test awal AI hanya mencakup query cocok dan tidak cocok. Test kemudian diperluas untuk:

- query kosong;
- query spasi saja;
- query partial;
- case-insensitive;
- list kosong;
- hasil tidak mengubah list asli;
- return `failure == null` pada use case;
- widget empty state ketika query `zzz`.

### Refactor yang dilakukan

1. Filter dipindahkan ke `SearchNotes` di domain.
2. Return type disamakan dengan kontrak use case lain.
3. Provider hasil mempertahankan `AsyncValue` melalui `whenData`.
4. Search bar dipindahkan ke `AppBar.bottom`, ditambah clear button dan style.
5. Ditambahkan widget test untuk pesan `Tidak ada catatan dengan judul`.

### Hasil verifikasi akhir

```text
flutter analyze
No issues found!

flutter test
All tests passed! (26 tests)

dart format --output=none --set-exit-if-changed lib test
0 files changed
```

---

## 6. Uji Manual

| Skenario | Input | Hasil yang diverifikasi | Screenshot |
|---|---|---|---|
| Query kosong | Tidak mengetik apa pun | Semua catatan tampil; jika database kosong tampil empty state awal | `Screenshots/01-empty-search.jpg` |
| Query cocok | `Clean` | Catatan berjudul `CleanNotes` tampil dan clear button muncul | `Screenshots/02-search-results.jpg` |
| Query tidak cocok | `zzz` | Empty state menampilkan query `zzz` | `Screenshots/03-empty-state-query.jpg` |

---

## 7. Tabel Keputusan AI

| Bagian | Usulan AI | Keputusan | Alasan |
|---|---|---|---|
| Algoritma filter | `where` + lowercase | Terima | Sesuai kebutuhan dan lulus unit test |
| `SearchNotes.call()` | Return `List<Note>` | Tolak + refactor | Tidak mengikuti kontrak error handling |
| `searchQueryProvider` | `StateProvider<String>` | Terima | Sesuai kebutuhan query lokal |
| `filteredNotesProvider` | `Provider<List<Note>>` + `.value ?? []` | Tolak + tulis ulang | Menyembunyikan loading/error |
| Search bar | `TextField` sederhana | Terima + refactor | Ditempatkan di AppBar, ditambah clear button |
| Test | Kasus cocok/tidak cocok | Terima sebagai awal + tambah | Edge case dan widget belum tercakup |

---

## 8. Refleksi

- **Halusinasi paling berbahaya:** provider list biasa yang menelan loading state karena terlihat sederhana dan bisa luput tanpa pemahaman `AsyncValue`.
- **Prompt paling membantu:** prompt yang menyebut struktur folder, entity, kontrak failure, dependency rule, dan larangan database call dari widget.
- **Refactor utama:** filter dipindahkan ke use case domain dan provider tetap mengembalikan `AsyncValue`.
- **Keputusan tersulit:** menolak kode yang lebih pendek demi mempertahankan konsistensi arsitektur dan perilaku async.
- **Pelajaran:** AI kuat pada boilerplate dan draft test, tetapi klaim API, kontrak layer, dan state management harus dianggap hipotesis sampai dibuktikan.
