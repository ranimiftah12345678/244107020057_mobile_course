# Profiling Guide

## Before

1. Jalankan `flutter run --profile` pada device yang sama.
2. Buka DevTools Performance dan tekan Record.
3. Jalankan skenario: list, scroll, search, detail/back, sync.
4. Stop recording dan simpan Flame Chart sebagai `screenshots/before-profile.png`.
5. Catat frame time, frame merah/kuning, dan top UI-thread event.

## After

1. Gunakan build Week 11 pada device dan skenario yang sama.
2. Record ulang dengan durasi dan interaksi yang sama.
3. Simpan Flame Chart sebagai `screenshots/after-profile.png`.
4. Bandingkan rebuild, UI timeline, serta heap snapshot.

## Screenshot runtime

`test/capture_screenshots_test.dart` merender `NotesPage` pada surface 393 x
852 px dan menyimpan hasil `RenderRepaintBoundary.toImage()` ke:

- `screenshots/before-profile.png` — daftar baseline dengan beberapa notes dan
  dirty count.
- `screenshots/after-profile.png` — daftar Week 11 setelah optimasi dengan
  cache/rebuild separation pada kode produksi.

Screenshot ini adalah bukti visual runtime, bukan screenshot Flame Chart.

## Catatan kejujuran pengukuran

Windows profile membutuhkan workload C++ Visual Studio yang belum tersedia.
Target Web profile dapat dipakai untuk membuka DevTools Performance. Angka
frame/heap hanya boleh ditambahkan setelah benar-benar dibaca dari DevTools
pada device; laporan ini sengaja tidak membuat angka sintetis.
