# Laporan Coverage

## Perintah

```text
flutter test --coverage
```

Perintah tersebut menghasilkan `coverage/lcov.info`. File generated tidak
disimpan sebagai source code dan diabaikan oleh `.gitignore`.

## Cara membaca

- Periksa file dan fungsi domain yang belum tersentuh.
- Prioritaskan cabang validasi, error handling, dan state loading/error.
- Jangan menambah test yang hanya menjalankan baris kode tanpa assertion
  perilaku.

## Status submission

Pada validasi lokal Week 12, `flutter test --coverage` berhasil menghasilkan
`coverage/lcov.info` dengan:

```text
Total lines: 357
Covered lines: 256
Line coverage: 71.71%
```

Test unit, widget, golden, dan integration sudah disediakan. Coverage dipakai
sebagai petunjuk untuk memperluas cabang error/loading yang belum tersentuh.

## Interpretasi

- **256/357 baris** berarti 256 baris source yang terukur dieksekusi oleh suite
  coverage; ini bukan persentase seluruh kemungkinan perilaku aplikasi.
- Angka 71,71% tidak membuktikan semua skenario bisnis sudah tervalidasi.
- Integration test belum masuk sebagai hasil eksekusi device pada angka ini.
- Area yang masih layak diperluas meliputi cabang UI/AI, error persistence
  device, dan alur sinkronisasi pada platform nyata.
