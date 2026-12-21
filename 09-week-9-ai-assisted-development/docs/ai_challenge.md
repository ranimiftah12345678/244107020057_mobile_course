# AI Challenge — Week 9: AI-Assisted Development

**Mahasiswa:** Rani Miftahus Saadah (244107020057)

## Workflow yang Digunakan

```
1. Prompt → instruksi + konteks proyek (formula 5 slot)
2. Generate → AI mengusulkan kode
3. Verify → baca tiap baris, grep, cek konsistensi arsitektur
4. Test → flutter analyze + flutter test hijau
5. Refactor → pindah filter ke use case domain, perbaiki provider type
6. Explain → mampu jelaskan setiap keputusan
```

## Halusinasi yang Ditemukan

| # | Halusinasi AI | Cara Membuktikan | Tindakan |
|---|---|---|---|
| 1 | `SearchNotes.call()` return `List<Note>` langsung | Grep use case lain → semua pakai record `({results, failure})` | Refactor return type ke record yang konsisten |
| 2 | `filteredNotesProvider` bertipe `Provider<List<Note>>` pakai `.value ?? []` | `noteListProvider` adalah `AsyncValue` — `.value` null saat loading | Tulis ulang ke `Provider<AsyncValue<List<Note>>>` via `whenData` |

## Keputusan Teknis

- **Diterima:** `SearchNotes` use case (logika filter benar), `searchQueryProvider` (idiomatik Riverpod)
- **Ditolak + Tulis Ulang:** `filteredNotesProvider` — desain salah, menyembunyikan loading state
- **Diterima + Refactor:** search bar `TextField` dipindah ke `AppBar.bottom`, bukan di body

Lihat detail lengkap: [`docs/ai-log.md`](ai-log.md)
