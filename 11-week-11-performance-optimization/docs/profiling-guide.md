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

## Catatan kejujuran pengukuran

Environment saat pengerjaan tidak memiliki platform project untuk menjalankan
Windows profile (`No Windows desktop project configured`). Screenshot di folder
submission hanya merupakan capture status keterbatasan environment. Angka
frame/heap boleh ditambahkan setelah benar-benar dibaca dari DevTools pada
device; laporan ini sengaja tidak membuat angka sintetis.
