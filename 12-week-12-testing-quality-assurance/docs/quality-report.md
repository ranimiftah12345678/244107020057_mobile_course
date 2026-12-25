# Laporan Jaminan Kualitas

## Kesimpulan

Build source berhasil melewati static analysis, format check, dan 39 test
otomatis pada folder `test/`. Coverage line tercatat 71,71%. Integration test
telah ditulis, tetapi eksekusinya tertunda karena keterbatasan device/platform
di environment pengembangan. Dengan demikian, kualitas unit/widget/regression
dan golden test berstatus baik; validasi device nyata masih menjadi pekerjaan
lanjutan.

## Temuan dan mitigasi

| Risiko | Test yang melindungi |
|---|---|
| Judul kosong tersimpan | Unit test validasi empty/whitespace |
| Database gagal tetapi UI terlihat kosong | Unit fake failure dan widget error state |
| Tombol/form berubah sehingga alur tambah rusak | Widget test dengan `Key` |
| Provider dan dialog tidak terhubung | Integration test alur tambah catatan |
| Perubahan baseline Week 11 merusak fitur lama | Regression suite pada `test/clean_arch_test.dart` dan `test/search_filter_test.dart` |

## Prinsip kualitas

- Test memeriksa perilaku yang terlihat, bukan implementasi private.
- Fake repository dipakai pada unit test/regression; fake notifier dipakai pada
  widget dan integration test agar tidak ada jaringan atau database produksi.
- Kasus edge dan error ditulis eksplisit.
- Integration test dipisahkan dari suite lokal karena membutuhkan binding dan
  device/emulator.
- Coverage dipakai untuk menemukan area yang belum tersentuh, bukan sebagai
  target angka semata.

## Batasan

Gemini tidak dipanggil pada test. Integration test yang ada menguji alur notes
dengan fake notifier, bukan SQLite device atau API remote. Pengujian device
SQLite/secure storage nyata dapat ditambahkan pada CI atau emulator khusus jika
diperlukan.

Percobaan integration test menghasilkan kendala berikut:

1. Chrome: `Web devices are not supported for integration tests yet`.
2. Windows: `Building with plugins requires symlink support`; Developer Mode
   belum aktif pada environment.
3. Tanpa `-d`: Flutter menemukan beberapa target, tetapi tidak ada device
   integration yang dapat dipilih secara valid.

Kendala ini bukan kegagalan assertion pada skenario, melainkan keterbatasan
target eksekusi.

## Rekomendasi tindak lanjut

1. Jalankan `flutter test integration_test/app_test.dart -d <android-device>`
   pada emulator atau perangkat Android.
2. Aktifkan Developer Mode dan pastikan Visual Studio C++ workload tersedia
   sebelum menjalankan target Windows.
3. Tambahkan integration test yang menggunakan SQLite device apabila validasi
   persistence nyata menjadi requirement CI.
