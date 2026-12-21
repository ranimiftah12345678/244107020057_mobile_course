# AI Review vs Keputusan — Week 8

## Prompt

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test.
Berikan temuan, alasan, dan usulan perbaikan.
```

## Ringkasan verifikasi

| Temuan AI | Verifikasi | Keputusan |
|---|---|---|
| Validasi judul kosong perlu berada di use case | Terbukti sebagai aturan bisnis yang bisa diuji tanpa Flutter | Diterima |
| Input whitespace perlu diuji | Terbukti oleh `validate_note_test.dart` | Diterima |
| Error validasi harus sampai ke UI | Awalnya `NoteListNotifier.add()` mengabaikan `failure` | Diterima dan diperbaiki |
| Semua saran style harus diterapkan | Tidak semua berdampak pada perilaku | Hanya yang relevan diterapkan |

Keputusan AI diverifikasi terhadap dependency rule dan hasil test. Domain tetap tidak mengimpor Flutter, sqflite, atau package data.
