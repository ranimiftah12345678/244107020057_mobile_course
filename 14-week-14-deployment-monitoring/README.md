# Minggu 14 - Deployment dan Monitoring

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata Kuliah | Pemrograman Mobile |
| Minggu | 14 |

## 1. Tujuan

Praktikum ini menerapkan materi Codelab Minggu 14 tentang deployment beta,
release management, monitoring aplikasi, crash triage, dan analisis log yang
aman. Project dibuat sebagai dashboard release monitor yang menampilkan kandidat
build, metrik kesehatan, antrian issue, dan keputusan memperluas atau menahan
distribusi.

Referensi: [Codelab Week 14 - Deployment & Monitoring](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html)

## 2. Fitur Utama

- Status kandidat `1.2.0+15` pada track internal testing.
- Metrik crash-free sessions, beta testers, dan issue baru.
- Progress app launches, notes created, dan sync success.
- Triage issue non-fatal sync timeout.
- Keputusan sementara untuk menahan perluasan beta.
- Catatan privasi agar event tidak mengirim isi catatan atau data pribadi.

## 3. Teknologi yang Digunakan

- Flutter dan Dart
- Material 3
- Chrome/Web untuk inspeksi UI
- Konsep Google Play Internal testing
- Konsep Firebase Crashlytics dan Analytics

## 4. Struktur Project

```text
14-week-14-deployment-monitoring/
├── lib/main.dart
├── test/widget_test.dart
├── docs/release-report.md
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

## 6. Dokumentasi Screenshot Praktikum

![Release monitoring dashboard di Microsoft Edge](screenshots/edge-release-monitor.png)

Aplikasi berhasil dibangun sebagai Web release, dilayani secara lokal, dan
dijalankan pada Microsoft Edge. Dashboard menampilkan kandidat beta, metrik
kesehatan, triage issue, dan peringatan privasi. Angka pada tampilan merupakan
data demo untuk latihan UI dan tidak diklaim sebagai bukti dashboard Firebase atau
Play Console yang sebenarnya.

## 7. Pengujian

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS |
| `flutter analyze --fatal-infos` | PASS — no issues found |
| `flutter test` | PASS — 1 widget test |
| `flutter build web --release` | PASS |
| `flutter run -d edge` (debug) | Terblokir koneksi DWDS pada environment |
| Web release + Microsoft Edge | PASS — screenshot tersedia |

## 8. Deployment dan Monitoring Nyata

Project ini belum mengunggah AAB ke Google Play Console/Firebase App Distribution
dan belum menghubungkan Firebase Crashlytics atau Analytics. `docs/release-report.md`
mencatat prosedur yang harus dilakukan pada perangkat dan layanan yang memiliki
akses. Dengan demikian, dashboard demo tidak disamakan dengan bukti distribusi
atau telemetry cloud yang belum tersedia.

## 9. Privasi dan Keamanan

- Hanya event non-sensitif seperti nama aksi dan screen yang boleh dicatat.
- Isi catatan, email, token, URL privat, dan user ID tidak dikirim ke telemetry.
- Crash fatal hanya diuji pada build/perangkat khusus pengujian.
- Signing key, password, dan keystore tidak disimpan di repository.

## 10. Refleksi

Keputusan rilis harus dibuat dari gabungan crash-free sessions, issue baru,
jumlah pengguna terdampak, versi, dan reproduksi. Satu metrik tidak cukup untuk
menentukan akar masalah. Jika issue berdampak pada alur utama, distribusi perlu
ditahan sampai perbaikan diverifikasi pada kandidat baru.

## 11. Kesimpulan

Praktikum Week 14 menghasilkan dashboard release monitoring dan release report
yang mengikuti alur codelab. Batasan akses layanan cloud dicatat secara eksplisit;
data demo tidak dipresentasikan sebagai bukti deployment atau monitoring nyata.
