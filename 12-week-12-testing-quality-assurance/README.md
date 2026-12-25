# Week 12 - Testing dan Jaminan Kualitas

> **Project:** Clean Notes | **Fokus:** unit test, widget test, fake repository,
> integration test, dan coverage.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |

## Tujuan

Week 12 memvalidasi perilaku penting Clean Notes dari domain sampai UI. Test
tidak memakai API AI sungguhan dan integration flow memakai notifier terkontrol
agar hasilnya deterministik.

## Cakupan pengujian

| Lapisan | File | Skenario utama |
|---|---|---|
| Unit | `test/week12_unit_test.dart` | Judul valid, judul kosong/spasi, repository error |
| Unit/regression | `test/clean_arch_test.dart` | Model, use case, SQLite in-memory, cache, sync |
| Widget | `test/widget_test.dart` | Empty state, tambah catatan, error loading |
| Widget/golden | `test/capture_screenshots_test.dart` | Render surface 393 x 852 |
| Integration | `integration_test/app_test.dart` | Buka halaman, tambah catatan, catatan tampil |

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

`flutter test` mencakup unit, widget, dan regression tests. Integration test
dijalankan terpisah pada device/emulator karena membutuhkan binding integrasi.

## Hasil pemeriksaan

- `flutter analyze`: **PASS — No issues found**.
- `flutter test`: **PASS — 39 tests passed**.
- `flutter test --coverage`: **PASS — 256/357 lines covered (71,71%)**.
- `dart format --output=none --set-exit-if-changed lib test integration_test`:
  **PASS**.
- `flutter test integration_test/app_test.dart -d chrome`: tidak dapat
  dijalankan karena Flutter belum mendukung integration test pada Web device.
- `flutter test integration_test/app_test.dart` tanpa `-d`: tidak dapat memilih
  device karena Windows/Chrome/Edge terdeteksi, tetapi tidak ada device
  integration yang tersedia.

Integration test tetap disediakan dan siap dijalankan pada emulator Android,
perangkat fisik, atau target desktop dengan toolchain yang sesuai.

## Struktur

```text
lib/                 source Clean Notes
test/                unit, widget, regression, dan golden tests
integration_test/    alur tambah catatan end-to-end
docs/                skenario dan laporan QA
screenshots/         bukti visual aplikasi
```

## Refleksi

- Fake repository membuat test tidak bergantung pada database produksi, jaringan,
  API key, atau server yang berubah.
- Widget test membuktikan tampilan dan interaksi lokal dengan cepat.
- Integration test membuktikan beberapa bagian bekerja bersama, tetapi lebih
  mahal dijalankan dan membutuhkan device.
- Test yang berguna harus gagal ketika perilaku rusak; jumlah test saja bukan
  ukuran kualitas.
