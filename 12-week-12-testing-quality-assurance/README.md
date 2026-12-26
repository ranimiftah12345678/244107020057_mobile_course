# Week 12 - Testing dan Jaminan Kualitas

> **Project:** Clean Notes | **Fokus:** unit test, widget test, fake dependency,
> integration test, golden test, dan coverage.

## Ringkasan hasil

| Pemeriksaan | Hasil |
|---|---|
| Static analysis | **PASS** — no issues found |
| Format check | **PASS** |
| Unit/widget/regression/golden tests | **PASS** — 39 test |
| Line coverage | **71,71%** — 256 dari 357 baris |
| Integration test | **Tersedia, belum dieksekusi** — device target belum tersedia |

Laporan formal dan keputusan kualitas tersedia di
[`docs/final-report.md`](docs/final-report.md). Dokumen tersebut menjadi
ringkasan utama hasil Week 12; dokumen lain berisi rincian skenario, coverage,
checklist, dan batasan environment.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |

## Tujuan

Week 12 memvalidasi perilaku penting Clean Notes dari domain sampai UI. Test
tidak memakai API AI sungguhan. Unit dan widget test memakai dependency yang
dikendalikan test, sedangkan integration test memakai notifier terkontrol agar
alur tambah catatan tetap deterministik.

## Cakupan pengujian

| Lapisan | File | Skenario utama |
|---|---|---|
| Unit | `test/week12_unit_test.dart` | Judul valid, judul kosong/spasi, repository error |
| Unit/regression | `test/clean_arch_test.dart` | Model, use case, SQLite in-memory, cache, sync |
| Widget | `test/widget_test.dart` | Empty state, tambah catatan, error loading |
| Golden | `test/capture_screenshots_test.dart` | Render surface 393 x 852 |
| Integration | `integration_test/app_test.dart` | Buka halaman, isi form, simpan, verifikasi daftar |

### Skenario dan alasan

1. **Sukses:** judul valid diteruskan ke repository dan catatan dapat ditambah.
2. **Edge case:** judul kosong atau hanya spasi ditolak sebelum repository
   dipanggil.
3. **Error:** kegagalan database diteruskan sebagai `Failure` dan kegagalan
   pemuatan ditampilkan sebagai error state di UI.
4. **Alur utama:** pengguna mengisi form tambah catatan sampai judul tampil di
   daftar.

Detail perilaku dan batasan ada di [`docs/testing-scenarios.md`](docs/testing-scenarios.md),
[`docs/quality-report.md`](docs/quality-report.md), dan
[`docs/coverage-report.md`](docs/coverage-report.md).

## Perintah validasi

```text
flutter pub get
flutter analyze
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d <device_id>
dart format --output=none --set-exit-if-changed lib test integration_test
```

`flutter test` mencakup unit, widget, regression, dan golden tests yang berada di
folder `test/`. File pada `integration_test/` dijalankan terpisah pada
device/emulator karena membutuhkan binding integrasi.

## Hasil pemeriksaan

- `flutter analyze`: **PASS — No issues found**.
- `flutter test`: **PASS — 39 unit/widget/regression/golden tests passed**.
- `flutter test --coverage`: **PASS — 256/357 lines covered (71,71%)**.
- `dart format --output=none --set-exit-if-changed lib test integration_test`:
  **PASS**.
- `flutter test integration_test/app_test.dart -d chrome`: **BLOCKED** karena
  Flutter belum mendukung integration test pada Web device.
- `flutter test integration_test/app_test.dart -d windows`: **BLOCKED** karena
  Windows memerlukan Developer Mode/symlink support untuk membangun plugin.
- `flutter test integration_test/app_test.dart` tanpa `-d`: **BLOCKED** karena
  terdapat beberapa target (Windows/Chrome/Edge), tetapi tidak ada device
  integration yang dapat dipilih secara valid.

Integration test tetap disediakan dan siap dijalankan pada emulator Android atau
perangkat fisik. Eksekusi pada Windows memerlukan Developer Mode serta
toolchain desktop yang sesuai.

## Dokumentasi Screenshot Praktikum

Screenshot visual Week 12 memakai surface 393 x 852 px dan digunakan sebagai
bukti golden/runtime untuk memeriksa tampilan daftar notes.

| Kondisi | Screenshot | Keterangan |
|---|---|---|
| Sebelum runtime | ![Before profile](screenshots/before-profile.png) | Daftar dengan beberapa notes dirty dan status sinkronisasi |
| Sesudah runtime | ![After profile](screenshots/after-profile.png) | Daftar setelah runtime dengan satu note |

Screenshot ini berasal dari `test/capture_screenshots_test.dart`. Aplikasi juga
berhasil dibangun sebagai Web Server untuk inspeksi manual pada Chrome; namun
Chrome headless pada environment ini tidak berhasil menyimpan capture tambahan.
Karena itu hanya screenshot yang benar-benar tersedia yang dicantumkan di sini.

## Struktur

```text
lib/                 source Clean Notes
test/                unit, widget, regression, dan golden tests
integration_test/    alur tambah catatan dengan fake notifier
docs/                skenario dan laporan QA
screenshots/         bukti visual aplikasi
```

## Refleksi

- Fake repository/notifier membuat test tidak bergantung pada database produksi,
  jaringan, API key, atau server yang berubah.
- Widget test membuktikan tampilan dan interaksi lokal dengan cepat.
- Integration test memeriksa kerja sama widget, provider, dialog, dan list,
  tetapi belum memvalidasi database device atau API remote karena memakai fake
  notifier dan belum berhasil dijalankan pada device environment ini.
- Test yang berguna harus gagal ketika perilaku rusak; jumlah test saja bukan
  ukuran kualitas.
