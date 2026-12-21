# Performance Report

## Ringkasan eksekutif

Optimasi difokuskan pada tiga sumber kerja yang jelas di Clean Notes: luasnya
subtree rebuild, subscription Riverpod yang terlalu lebar, dan query SQLite
berulang. Perubahan dibuat lokal pada presentation dan repository, tanpa
mengubah kontrak domain.

## Baseline dan hasil yang dapat diverifikasi

| Area | Baseline | Setelah optimasi | Verifikasi |
|---|---|---|---|
| Rebuild UI | Satu `NotesPage` membaca empat sumber state dinamis. | Subscription dipisah ke tiga consumer kecil dan page shell menjadi stateless. | `flutter analyze`, widget regression test, dan inspeksi struktur consumer. |
| Sync state | Tombol membaca seluruh `syncProvider`. | Tombol memakai `select` untuk `isLoading`. | Review kode `_SyncStatusButton`; analyze PASS. |
| Pembacaan notes | `fetchNotes()` query dan parse SQLite setiap dipanggil. | Cache hit mengembalikan list immutable; mutasi melakukan invalidasi. | Test cache lulus; identitas list sama pada cache hit dan berbeda sesudah add. |
| List | Sudah memakai builder. | Dipertahankan sebagai `ListView.separated`. | Review kode `_NotesList`. |

## Profiling DevTools

Pengukuran ideal dilakukan dengan:

```text
flutter run --profile
```

Kemudian rekam skenario pada `docs/performance-findings.md` di tab Performance
dan bandingkan frame chart, UI timeline, serta Memory/Heap Snapshot.

Pada environment pemeriksaan ini, perintah `flutter run -d windows --profile`
berhenti dengan pesan **No Windows desktop project configured** karena folder
Week 11 memang hanya membawa `lib/`, `test/`, dan konfigurasi package dari
source Week 10. Karena itu laporan tidak mengarang frame time, jank count, atau
heap size. File screenshot submission diberi label keterbatasan capture, bukan
diklaim sebagai Flame Chart DevTools nyata.

## Bukti automated checks

```text
flutter analyze  -> PASS (No issues found)
flutter test     -> PASS (32 tests passed)
```

Test tambahan paling langsung untuk optimasi adalah:

```text
NoteRepositoryImpl (in-memory)
  fetchNotes kedua memakai cache dan mutasi menginvalidasi cache
```

## Trade-off dan refleksi

- Cache mempercepat read berulang, tetapi menambah kebutuhan invalidasi. Karena
  semua mutasi melewati repository, invalidasi ditempatkan di satu kelas dan
  diuji langsung.
- Ekstraksi widget menambah beberapa kelas private, tetapi membuat batas state
  dan alasan rebuild mudah ditinjau.
- `select` mengurangi rebuild namun harus dipakai hanya untuk state yang benar-
  benar diperlukan oleh widget.
- Optimasi tidak ditambahkan pada gambar atau pagination karena fitur notes
  saat ini tidak memiliki feed gambar dan belum membutuhkan paging.
