# Release Report - Clean Notes 1.2.0+15

## Status kandidat

| Item | Catatan |
|---|---|
| Versi | `1.2.0+15` |
| Track | Internal testing / beta terbatas |
| Commit | Dicatat setelah commit final Week 14 |
| Artefak | AAB dari pipeline Week 13 diperlukan untuk distribusi |
| Monitoring | Dashboard demo lokal pada project ini |
| Keputusan | Tahan perluasan beta sampai issue sync ditriase |

## Bukti dan batasan

Dashboard pada `lib/main.dart` mendemonstrasikan metrik yang perlu ditinjau
setelah rilis: crash-free sessions, tester, issue baru, event penggunaan, dan
triage. Nilai pada dashboard adalah data demo yang sengaja disamarkan, bukan hasil
dashboard Firebase atau Play Console yang sebenarnya.

Play Console, Firebase Crashlytics, dan Firebase Analytics belum dikonfigurasi
dalam environment ini. Oleh sebab itu tidak ada klaim bahwa AAB sudah diunggah,
tester sudah menerima invite, atau event sudah masuk ke dashboard cloud.

## Rencana verifikasi pada perangkat

1. Pastikan `flutter analyze`, `flutter test`, dan build AAB lulus pada commit kandidat.
2. Unggah AAB hanya ke Internal testing atau Firebase App Distribution privat.
3. Uji alur membuat dan menyinkronkan catatan pada perangkat beta.
4. Catat versi, perangkat, langkah reproduksi, dampak, dan bukti yang disamarkan.
5. Kirim hanya event non-sensitif seperti `beta_feedback_sent` dengan `screen_name`.
6. Tahan distribusi bila crash-free sessions turun atau issue berdampak pada alur utama.

## Penggunaan AI secara bertanggung jawab

Jika AI digunakan untuk membaca log, token, email, ID pengguna, URL privat, dan
payload catatan harus dihapus lebih dahulu. Saran AI diperlakukan sebagai
hipotesis, kemudian diverifikasi dengan reproduksi, stack trace, kode, dan test.
