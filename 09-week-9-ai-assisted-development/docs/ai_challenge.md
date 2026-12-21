# AI Challenge - Week 9: AI-Assisted Development

**Mahasiswa:** Rani Miftahus Saadah (244107020057)

## Workflow yang Digunakan

```
1. Prompt -> instruksi + konteks proyek (formula 5 slot)
2. Generate -> AI mengusulkan kode
3. Verify -> baca tiap baris, cek kontrak use case, dependency, dan async state
4. Test -> `flutter analyze` bersih dan 26 test hijau
5. Refactor -> pindah filter ke use case domain, pertahankan `AsyncValue`
6. Explain -> mampu menjelaskan setiap keputusan tanpa menerima output mentah
```

## Halusinasi yang Ditemukan

| # | Halusinasi AI | Cara Membuktikan | Tindakan |
|---|---|---|---|
| 1 | `SearchNotes.call()` return `List<Note>` langsung | Bandingkan use case lain: semua membawa `Failure?` dalam record | Refactor return type ke record yang konsisten |
| 2 | `filteredNotesProvider` bertipe `Provider<List<Note>>` pakai `.value ?? []` | `noteListProvider` menghasilkan `AsyncValue`; `.value` dapat null saat loading | Tulis ulang ke `Provider<AsyncValue<List<Note>>>` via `whenData` |

## Keputusan Teknis

- **Diterima:** algoritma filter dan `searchQueryProvider`.
- **Ditolak + refactor:** return type `SearchNotes` karena tidak mengikuti kontrak error handling.
- **Ditolak + tulis ulang:** provider list biasa karena menyembunyikan loading/error state.
- **Diterima + refactor:** `TextField` dipindah ke `AppBar.bottom`, ditambah clear button.

## Bukti Akhir

- `flutter analyze` -> **No issues found!**
- `flutter test` -> **All tests passed (26 tests)**.
- `dart format --set-exit-if-changed lib test` -> **0 perubahan**.
- Uji manual query kosong, cocok (`Clean`), dan tidak cocok (`zzz`) memiliki screenshot.

Detail prompt, output awal, akar masalah, bukti, dan refleksi tersedia di [`ai-log.md`](ai-log.md). Detail implementasi dan laporan praktikum tersedia di [`../README.md`](../README.md).
