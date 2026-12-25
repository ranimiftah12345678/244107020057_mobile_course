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

## Profiling DevTools dan screenshot runtime

Pengukuran ideal dilakukan dengan:

```text
flutter run --profile
```

Kemudian rekam skenario pada `docs/performance-findings.md` di tab Performance
dan bandingkan frame chart, UI timeline, serta Memory/Heap Snapshot.

Project Week 11 sekarang sudah memiliki konfigurasi Windows dan Web melalui
`flutter create --platforms=windows,web`. Pada mesin pengerjaan, Windows
profile build memerlukan komponen Visual Studio C++ yang belum tersedia, jadi
target Web profile digunakan sebagai alternatif yang dapat dijalankan.

`screenshots/before-profile.png` dan `screenshots/after-profile.png` dibuat
oleh `test/capture_screenshots_test.dart` menggunakan
`RenderRepaintBoundary.toImage()` pada widget `NotesPage` yang sama. Keduanya
adalah bukti tampilan runtime baseline dan optimized pada surface 393 x 852,
bukan Flame Chart DevTools. Metrik frame time, jank count, dan heap size tetap
tidak ditulis sebagai angka karena belum diekspor dari sesi DevTools nyata.

## Bukti automated checks

```text
flutter analyze  -> PASS (No issues found)
flutter test     -> PASS (32 regression tests + 2 capture tests)
flutter build web --profile -> PASS (JavaScript profile build)
widget capture   -> `flutter test test/capture_screenshots_test.dart`
                    generates 2 runtime PNG files at 393 x 852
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
