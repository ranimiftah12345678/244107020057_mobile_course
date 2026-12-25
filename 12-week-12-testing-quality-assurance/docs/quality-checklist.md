# Checklist Week 12

| Item penilaian | Status | Bukti |
|---|---|---|
| Unit test perilaku sukses | PASS | `test/week12_unit_test.dart` |
| Unit test input invalid | PASS | Empty dan whitespace title |
| Unit test error dependency | PASS | Fake repository `LocalFailure` |
| Widget test tampilan awal | PASS | Empty state existing test |
| Widget test interaksi | PASS | Form tambah catatan dengan `Key` |
| Widget test error state | PASS | Error notifier dan tombol retry |
| Fake repository/dependency | PASS | Fake repository dan fake notifier |
| Integration test alur utama | TERSEDIA | `integration_test/app_test.dart` |
| Integration execution | TERBATAS | Web unsupported; Windows perlu symlink support |
| Coverage | PASS | 256/357 lines = 71,71% |
| Analyze | PASS | No issues found |
| Format check | PASS | Tidak ada file yang perlu diformat |
| Automated test suite non-integration | PASS | 39 tests passed |

## Keputusan kualitas

Test menargetkan perilaku yang penting bagi pengguna: validasi input, penyimpanan
catatan, tampilan error, dan alur tambah catatan. API AI tidak dipanggil agar
hasil dapat diulang tanpa jaringan atau API key. Status integration diberi label
terpisah agar tidak disalahartikan sebagai test yang sudah berhasil dijalankan
pada device.
