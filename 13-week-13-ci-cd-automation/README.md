# Minggu 13 - CI/CD dan Otomatisasi

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata Kuliah | Pemrograman Mobile |
| Minggu | 13 |

## 1. Tujuan

Praktikum ini menerapkan materi Codelab Minggu 13 tentang CI/CD dan otomasi.
Project menampilkan ringkasan pipeline Flutter yang menjalankan format check,
static analysis, test, dan build Android. Workflow GitHub Actions juga disiapkan
untuk menyimpan APK dan AAB sebagai artefak yang dapat ditinjau.

Referensi: [Codelab Week 13 - CI/CD & Automation](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html)

## 2. Fitur Utama

- Dashboard status pipeline `Flutter CI`.
- Tahap checkout, format, analyze, test, dan build.
- Informasi versi aplikasi `1.2.0+15`.
- Ringkasan coverage dan artefak APK/AAB.
- Peringatan keamanan bahwa secret dan keystore tidak disimpan di source code.
- Workflow `.github/workflows/flutter-ci.yml` dengan permission minimum.

## 3. Teknologi yang Digunakan

- Flutter dan Dart
- GitHub Actions
- YAML workflow
- Git dan GitHub
- Chrome/Web untuk inspeksi UI

## 4. Struktur Project

```text
13-week-13-ci-cd-automation/
├── ../.github/workflows/week13-flutter-ci.yml
├── lib/main.dart
├── test/widget_test.dart
├── web/index.html
├── pubspec.yaml
└── README.md
```

## 5. Cara Menjalankan

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter run -d chrome
```

Workflow CI berada pada `.github/workflows/week13-flutter-ci.yml` di root
repository agar terdeteksi GitHub Actions. Job memakai `working-directory`
khusus karena project Week 13 berada sebagai subfolder. Workflow dijalankan pada
push/pull request ke `main` atau secara manual melalui `workflow_dispatch`.

## 6. Dokumentasi Screenshot Praktikum

Aplikasi berhasil dijalankan dengan `flutter run -d chrome` dan halaman Web
berhasil dilayani oleh Web Server pada port praktikum. Dashboard menampilkan
pipeline demo, satu widget test project, versi `1.2.0+15`, serta target artefak APK
dan AAB sebagai target workflow.

Capture PNG dari Chrome tidak dapat disimpan pada environment ini: mode headless
Chrome gagal menulis file dan `flutter screenshot` memang belum mendukung device
Chrome. File capture yang salah tidak dipertahankan dan tidak dirujuk sebagai
bukti. Screenshot dapat diambil ulang secara manual dari window Chrome setelah
menjalankan perintah pada bagian Cara Menjalankan.

## 7. Pengujian

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS |
| `flutter analyze --fatal-infos` | PASS — no issues found |
| `flutter test` | PASS — 1 widget test |
| `flutter run -d chrome` | Berhasil start; capture PNG terblokir oleh environment |

Workflow juga mendefinisikan `flutter build apk --release` dan
`flutter build appbundle --release`. Artefak tersebut hanya dinyatakan tersedia
setelah job GitHub Actions benar-benar selesai lulus.

## 8. Keamanan dan Versioning

- `contents: read` digunakan sebagai permission minimum.
- Secret, password, token, dan keystore tidak dimasukkan ke repository.
- Versi `1.2.0+15` memisahkan semantic version dari build number.
- Nilai `--dart-define` pada aplikasi client tidak dianggap sebagai secret.

## 9. Refleksi

Pipeline membuat pemeriksaan berulang menjadi konsisten dan mencegah perubahan
yang belum diformat, dianalisis, atau diuji untuk langsung dianggap siap rilis.
Build sukses belum berarti aplikasi siap dipublikasikan karena signing,
permission, pengujian perangkat, dan review keamanan tetap membutuhkan pemeriksaan
manual.

## 10. Kesimpulan

Praktikum Week 13 menghasilkan dashboard CI/CD dan workflow GitHub Actions yang
mengotomatisasi format, analisis, test, build, serta upload artefak Android sesuai
alur pada codelab.
