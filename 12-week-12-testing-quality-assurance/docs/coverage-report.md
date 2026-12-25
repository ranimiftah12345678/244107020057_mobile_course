# Coverage Report

## Perintah

```text
flutter test --coverage
```

Perintah tersebut menghasilkan `coverage/lcov.info`. File generated tidak
disimpan sebagai source code; hasil coverage sebaiknya dibaca setelah command
dijalankan pada environment target.

## Cara membaca

- Periksa file dan fungsi domain yang belum tersentuh.
- Prioritaskan cabang validasi, error handling, dan state loading/error.
- Jangan menambah test yang hanya menjalankan baris kode tanpa assertion
  perilaku.

## Status submission

`flutter test --coverage` berhasil menghasilkan `coverage/lcov.info` dengan:

```text
Total lines: 357
Covered lines: 256
Line coverage: 71.71%
```

Test unit, widget, golden, dan integration sudah disediakan. Coverage dipakai
sebagai petunjuk untuk memperluas cabang error/loading yang belum tersentuh,
bukan sebagai jaminan kualitas tunggal.
