# Quality Report

## Temuan dan mitigasi

| Risiko | Test yang melindungi |
|---|---|
| Judul kosong tersimpan | Unit test validasi empty/whitespace |
| Database gagal tetapi UI terlihat kosong | Unit fake failure dan widget error state |
| Tombol/form berubah sehingga alur tambah rusak | Widget test dengan `Key` |
| Provider dan dialog tidak terhubung | Integration test alur tambah catatan |
| Perubahan Week 11 merusak fitur lama | Regression suite Week 10/11 |

## Prinsip kualitas

- Test memeriksa perilaku yang terlihat, bukan implementasi private.
- Fake repository dipakai pada unit/widget test agar tidak ada jaringan atau
  database produksi.
- Kasus edge dan error ditulis eksplisit.
- Integration test dijalankan terpisah pada device karena membutuhkan binding
  integrasi.
- Coverage dipakai untuk menemukan area yang belum tersentuh, bukan sebagai
  target angka semata.

## Batasan

Gemini tidak dipanggil pada test. Integration test yang ada menguji alur notes
dengan fake notifier. Pengujian device SQLite/secure storage nyata dapat
ditambahkan pada CI atau emulator khusus jika diperlukan. Percobaan pada Chrome
gagal dengan pesan `Web devices are not supported for integration tests yet`;
percobaan tanpa device id juga gagal karena environment tidak memiliki device
integration yang tersedia. Ini adalah keterbatasan environment, bukan kegagalan
assertion alur test.
