# Laporan Akhir Week 12
## Testing dan Jaminan Kualitas — Clean Notes

| Identitas | Keterangan |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |
| Project | Clean Notes |

## 1. Ringkasan eksekutif

Week 12 berfokus pada validasi kualitas aplikasi Clean Notes menggunakan unit
test, widget test, regression test, golden test, fake dependency, dan integration
test. Pengujian lokal berhasil melewati static analysis, format check, serta 39
test pada folder `test/`. Coverage line yang dihasilkan adalah **71,71%** atau
**256 dari 357 baris**.

Integration test untuk alur tambah catatan sudah tersedia. Namun, test tersebut
belum dapat dieksekusi pada environment ini karena Flutter Web belum mendukung
integration test dan target Windows memerlukan symlink support/Developer Mode.
Kondisi ini dicatat sebagai batasan environment, bukan disajikan sebagai test
yang berhasil.

## 2. Tujuan pengujian

1. Memastikan use case menerima input valid dan menolak input invalid.
2. Memastikan error repository diteruskan dengan benar.
3. Memastikan UI memiliki empty state, error state, dan interaksi form yang benar.
4. Memastikan perubahan baseline Week 11 tidak merusak model, repository, cache,
   search, dan sinkronisasi.
5. Memeriksa konsistensi visual melalui golden test.
6. Menyediakan integration test untuk alur utama tambah catatan.

## 3. Matriks cakupan

| Jenis | File | Cakupan | Status |
|---|---|---|---|
| Unit Week 12 | `test/week12_unit_test.dart` | Sukses, empty title, whitespace title, repository failure | PASS |
| Regression | `test/clean_arch_test.dart` | Model, use case, SQLite in-memory, cache, delete, sync | PASS |
| Search regression | `test/search_filter_test.dart` | Filter dan state pencarian | PASS |
| AI regression | `test/ai_feature_test.dart` | Sukses, fallback, invalid input, API key | PASS |
| Widget | `test/widget_test.dart` | Empty state, tambah catatan, error loading | PASS |
| Golden | `test/capture_screenshots_test.dart` | Dua baseline pada 393 x 852 | PASS |
| Integration | `integration_test/app_test.dart` | Dialog, form, provider, list | TERSEDIA; belum dieksekusi |

### Distribusi test otomatis

| File | Jumlah test |
|---|---:|
| `test/ai_feature_test.dart` | 5 |
| `test/capture_screenshots_test.dart` | 2 |
| `test/clean_arch_test.dart` | 14 |
| `test/search_filter_test.dart` | 10 |
| `test/week12_unit_test.dart` | 3 |
| `test/widget_test.dart` | 5 |
| **Total** | **39** |

## 4. Skenario penting

### 4.1 Input valid

`AddNote` menerima judul non-empty, mendelegasikan penyimpanan ke repository,
dan mengembalikan note ketika dependency berhasil.

### 4.2 Input invalid dan edge case

Judul kosong dan judul yang hanya berisi whitespace menghasilkan
`ValidationFailure`. Repository tidak dipanggil pada kedua kondisi tersebut.

### 4.3 Error dependency

Fake repository mengembalikan `LocalFailure` untuk mensimulasikan database yang
gagal. Use case meneruskan failure tersebut tanpa mengubahnya menjadi hasil
sukses.

### 4.4 Error state UI

Fake notifier dibuat gagal saat memuat notes. Widget kemudian harus menampilkan
pesan error dan tombol `Coba lagi`.

### 4.5 Alur utama

Integration test menyediakan alur `NotesPage` → buka dialog → isi judul dan isi
→ simpan → verifikasi catatan tampil. Notifier dikendalikan test sehingga alur
tidak bergantung pada SQLite atau API remote.

## 5. Hasil validasi

| Command | Hasil |
|---|---|
| `flutter analyze` | **PASS** — No issues found |
| `flutter test` | **PASS** — 39 test passed |
| `flutter test --coverage` | **PASS** — 256/357 lines, 71,71% |
| `dart format --output=none --set-exit-if-changed lib test integration_test` | **PASS** |
| `flutter test integration_test/app_test.dart -d chrome` | **BLOCKED** — Web integration test belum didukung |
| `flutter test integration_test/app_test.dart -d windows` | **BLOCKED** — perlu symlink support/Developer Mode |

## 6. Dependency test dan isolasi environment

- Fake repository tersedia untuk use case dan regression test.
- Fake notifier digunakan untuk widget dan integration flow.
- SQLite in-memory dipakai pada repository test agar tidak menyentuh database
  aplikasi pengguna.
- API Gemini tidak dipanggil pada test.
- Coverage, build, dan cache generated diabaikan oleh `.gitignore`.

## 6A. Bukti screenshot praktikum

| Bukti | File |
|---|---|
| Daftar notes sebelum runtime | [`screenshots/before-profile.png`](../screenshots/before-profile.png) |
| Daftar notes sesudah runtime | [`screenshots/after-profile.png`](../screenshots/after-profile.png) |

Kedua gambar dibuat melalui capture runtime Web pada viewport 393 x 852 px di
Microsoft Edge. Golden test tetap tersedia sebagai pengujian widget terpisah.
Browser memakai fallback repository in-memory karena SQLite native tidak tersedia
langsung di Web; tidak ada gambar sintetis yang digunakan.

## 7. Analisis risiko

| Risiko | Mitigasi |
|---|---|
| Judul kosong tersimpan | Validasi unit untuk empty dan whitespace |
| Database gagal tetapi UI terlihat kosong | Fake failure dan widget error-state test |
| Kontrol form berubah | `Key` pada field dan tombol |
| Cache tidak diinvalidasi | Regression test pada repository in-memory |
| Perubahan filter merusak daftar | Search/filter regression test |
| Integration test dianggap sudah lulus padahal belum dijalankan | Status dipisahkan sebagai TERSEDIA/BLOCKED |

## 8. Batasan

1. Integration test belum mendapatkan eksekusi device nyata.
2. Pengujian SQLite pada integration layer dan secure storage platform belum
   dilakukan.
3. Integration flow memakai fake notifier sehingga belum membuktikan wiring ke
   database produksi.
4. Coverage 71,71% tidak berarti semua perilaku aplikasi sudah tervalidasi.

## 9. Rekomendasi lanjutan

1. Jalankan integration test pada emulator atau perangkat Android dengan
   `flutter test integration_test/app_test.dart -d <android-device>`.
2. Aktifkan Developer Mode dan pasang Visual Studio C++ workload untuk target
   Windows.
3. Tambahkan integration test persistence nyata jika menjadi requirement CI.
4. Perluas coverage pada cabang error UI/AI dan platform storage.

## 10. Kesimpulan

Implementasi Week 12 telah memenuhi cakupan unit, widget, fake dependency,
regression, golden, coverage, dan dokumentasi QA. Hasil lokal menunjukkan suite
non-integration stabil dengan 39 test lulus dan coverage 71,71%. Satu bagian
yang masih terbuka adalah eksekusi integration test pada device yang sesuai;
test dan prosedur eksekusinya sudah disiapkan secara eksplisit.
