# Week 10 - Integrasi Fitur AI

> **Fitur:** AI Assistant untuk aplikasi Clean Notes.

## Identitas

| Keterangan | Isi |
|---|---|
| Nama | Rani Miftahus Saadah |
| NIM | 244107020057 |
| Kelas | TI_3F |
| Mata kuliah | Pemrograman Mobile |
| Project | Clean Notes |

## Status Pengerjaan

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | PASS - No issues found |
| `flutter test` | PASS - 31 tests passed |
| API key | Tidak disimpan di source code |
| Fallback | Tersedia saat key kosong atau API gagal |

---

## 1. Tujuan Codelab

Week 10 menambahkan satu fitur AI ke project Week 5-9. Alur integrasi:

```text
UI -> Riverpod controller -> use case -> repository -> Gemini API
                                      |
                                      -> local fallback
```

Tujuan implementasi:

- memahami request ke LLM API;
- membuat chat interface dengan loading state;
- menggunakan system prompt dan user prompt;
- menyimpan API key dengan secure storage;
- menyediakan fallback ketika AI tidak tersedia;
- menguji request, parsing response, error, dan fallback tanpa API key nyata.

Referensi: [Codelab Week 10](https://jti-polinema.github.io/flutter-codelab/10-minggu-10-ai-feature-integration/index.html).

## 2. Fitur yang Dipilih

Fitur yang dipilih adalah **AI Chat Assistant**. Fitur ini relevan untuk Clean Notes karena pengguna dapat bertanya tentang cara mengelola catatan atau meminta saran singkat.

Isi database notes tidak otomatis dikirim ke API karena catatan dapat berisi informasi pribadi. Pengujian memakai pertanyaan anonim dan fake repository.

### Perilaku UI

1. Pengguna membuka AI Assistant dari ikon sparkle pada halaman Clean Notes.
2. Pengguna menulis pertanyaan pada input chat.
3. Tombol kirim menampilkan loading indicator.
4. Respons remote ditampilkan sebagai bubble assistant.
5. Jika key kosong atau API gagal, respons fallback lokal ditampilkan dengan label `Mode offline`.
6. Tombol key membuka dialog penyimpanan API key.
7. Tombol delete menghapus percakapan dari state UI.

## 3. Arsitektur dan File

```text
presentation/pages/ai_chat_page.dart
        |
presentation/providers/ai_chat_provider.dart
        |
domain/usecases/ask_ai_assistant.dart
        |
domain/repositories/ai_assistant_repository.dart
        |
data/gemini_ai_service.dart ---- data/ai_key_store.dart
        |                                  |
      HTTPS API                       secure storage
        |
data/gemini_ai_service.dart -> LocalAiFallback saat error
```

| File | Tanggung jawab |
|---|---|
| `lib/features/ai/data/gemini_ai_service.dart` | Request HTTPS, prompt, dan parsing response |
| `lib/features/ai/data/ai_key_store.dart` | Membaca dan menyimpan key melalui secure storage |
| `lib/features/ai/domain/usecases/ask_ai_assistant.dart` | Validasi pertanyaan dan fallback |
| `lib/features/ai/domain/repositories/ai_assistant_repository.dart` | Kontrak repository AI |
| `lib/features/ai/presentation/providers/ai_chat_provider.dart` | State percakapan dan loading |
| `lib/features/ai/presentation/pages/ai_chat_page.dart` | Chat interface |
| `lib/main.dart` | Route `/ai` |

## 4. Prompt Design

### 4.1 System prompt

```text
Kamu adalah asisten Clean Notes yang ramah. Jawab dalam Bahasa Indonesia,
maksimal 3 kalimat, jangan meminta atau mengungkap data pribadi, dan akui jika
tidak mengetahui jawaban.
```

### 4.2 User prompt

User prompt berasal dari input pengguna. Sebelum dikirim, whitespace dihapus dan pertanyaan kosong ditolak. Database notes tidak ditempelkan otomatis dan API key tidak masuk ke prompt atau log.

Contoh user prompt anonim:

```text
Apa cara sederhana membuat catatan belajar lebih terstruktur?
```

### 4.3 Output awal AI dan perbaikannya

AI awalnya menyarankan API key sebagai konstanta di file Dart dan parsing langsung ke `candidates[0]`. Usulan tersebut tidak diterima mentah.

Perbaikan:

1. key dipindahkan ke `flutter_secure_storage`;
2. status response divalidasi;
3. field response diperiksa sebelum cast;
4. timeout request ditambahkan;
5. repository abstraction dan fallback dipisahkan dari UI.

Detail prompt, output awal, verifikasi, dan keputusan ada di [`docs/ai-log.md`](docs/ai-log.md).

## 5. Keamanan, Privasi, dan Biaya

| Risiko | Mitigasi |
|---|---|
| API key bocor di Git | Key hanya disimpan melalui `flutter_secure_storage` |
| Data pribadi terkirim | Database notes tidak dikirim otomatis; system prompt melarang data pribadi |
| Key terlihat di UI/log | Input memakai `obscureText` dan key tidak dicetak |
| Biaya request meningkat | Request hanya saat send; output dibatasi 256 token |
| Request terlalu lama | Timeout 20 detik |
| API error atau rate limit | Fallback lokal dan label `Mode offline` |
| Respons kosong atau tidak valid | Validasi status HTTP dan field response |

API key pada test hanya berupa `test-key` dan tidak digunakan untuk request nyata.

## 6. Fallback dan Error Handling

```text
pertanyaan valid -> remote.ask()
                    | sukses -> respons AI
                    | gagal  -> LocalAiFallback
```

Fallback digunakan jika key belum disimpan, request timeout, status HTTP gagal, response tidak memiliki teks, atau terjadi error jaringan. Pertanyaan kosong ditolak sebelum request karena merupakan input tidak valid.

## 7. Testing

Perintah:

```text
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test
```

Test fitur AI mencakup:

| Skenario | Bukti |
|---|---|
| Pertanyaan di-trim | Fake repository menerima teks bersih |
| Remote sukses | Jawaban remote bukan fallback |
| Remote gagal | Local fallback dikembalikan |
| Pertanyaan kosong | `ArgumentError` sebelum request |
| API key tersedia | Key masuk sebagai query parameter |
| System prompt terkirim | Body request memiliki `systemInstruction` |
| Response valid | Text pada candidates berhasil diparse |
| API key kosong | Service melempar error |

Lima test tambahan pada `test/ai_feature_test.dart` menguji remote success, fallback, validasi input, API key, system prompt, parsing response, dan key kosong. Total seluruh project adalah **31 test lulus**.

Hasil jumlah test dan output terbaru dicatat setelah command final dijalankan.

## 8. Cara Menjalankan

```text
cd 10-week-10-ai-feature-integration
flutter pub get
flutter run
```

Untuk memakai Gemini secara nyata:

1. buka halaman Clean Notes;
2. tekan ikon sparkle;
3. tekan ikon key;
4. masukkan API key Gemini;
5. tekan Simpan;
6. kirim pertanyaan anonim.

Tanpa API key, aplikasi tetap dapat dijalankan dan memakai fallback lokal saat pertanyaan dikirim.

## 9. Bukti Tampilan Aplikasi

Screenshot dibuat menggunakan Flutter widget golden test pada surface **393 x 852 px**, yang menyerupai ukuran layar Android. Screenshot merender widget aplikasi yang sama dan tidak menggunakan API key nyata.

| No. | Tampilan | Screenshot |
|---:|---|---|
| 1 | Clean Notes dan akses menuju AI Assistant | ![Clean Notes](docs/screenshots/01-clean-notes-widget.png) |
| 2 | AI Assistant: empty state dan input pertanyaan | ![AI Assistant empty state](docs/screenshots/02-ai-assistant-widget.png) |
| 3 | Dialog penyimpanan API key | ![Dialog API key](docs/screenshots/03-ai-api-key-dialog.png) |
| 4 | Loading state saat request diproses | ![Loading state](docs/screenshots/04-ai-loading.png) |
| 5 | Respons fallback ketika layanan remote gagal | ![Fallback offline](docs/screenshots/05-ai-offline-fallback.png) |

Kelima screenshot dibuat dari widget aplikasi yang sama menggunakan golden test pada surface **393 x 852 px**, yang menyerupai ukuran layar Android. Capture tidak memakai API key nyata, koneksi Gemini, atau database produksi. API key pada dialog hanya berupa input uji dan tidak disimpan sebagai artefak repository. Screenshot fallback memperlihatkan label `Mode offline`, sedangkan screenshot loading memperlihatkan indikator dan label `Memproses...` sebelum remote/fallback mengembalikan jawaban.

## 10. Refleksi

### Fitur AI yang dipilih

AI Chat Assistant dipilih karena relevan untuk Clean Notes dan dapat memperlihatkan request API, prompt, loading, error, dan fallback tanpa mengirim data catatan pengguna.

### Perlindungan privasi

API key disimpan di secure storage, bukan source code. Isi database notes tidak otomatis dikirim. System prompt melarang permintaan atau pengungkapan data pribadi. Test memakai pertanyaan anonim.

### Fallback

Jika key tidak ada, jaringan gagal, timeout, status HTTP gagal, atau response kosong, use case memakai `LocalAiFallback`. UI memberi label `Mode offline`.

### Pelajaran UX mobile

Fitur AI membutuhkan loading state, pesan error yang ramah, batas panjang response, dan fallback. UX tidak boleh bergantung pada API yang selalu online.

## 11. Kesimpulan

AI Assistant berhasil diintegrasikan ke Clean Notes dengan pemisahan presentation, domain, dan data. Implementasi menggunakan system prompt, user prompt, secure storage, validasi response, timeout, dan fallback lokal. API key serta data sensitif tidak dimasukkan ke repository.

## Dokumentasi Pendukung

- [`docs/ai-log.md`](docs/ai-log.md) - prompt, output awal AI, verifikasi, dan keputusan.
- [`docs/ai_challenge.md`](docs/ai_challenge.md) - checklist Week 10.

## Status Laporan

| Pemeriksaan | Status | Catatan |
|---|---|---|
| AI Assistant dan chat interface | Selesai | Loading, remote response, dan fallback |
| API key security | Selesai secara desain | Key disimpan melalui secure storage |
| Privacy | Selesai secara desain | Isi notes tidak dikirim otomatis ke API |
| Fallback offline | Selesai | Dipakai saat key kosong atau remote gagal |
| `flutter analyze` | PASS menurut laporan | No issues found |
| `flutter test` | PASS menurut laporan | 31 test lulus |
| Gemini request nyata | Opsional | Membutuhkan API key dan jaringan |
