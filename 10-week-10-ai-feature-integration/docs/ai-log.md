# AI Log - Week 10

## 1. Konteks Project

Project dasar adalah Clean Notes dari Week 5-9. Project menggunakan Flutter, Riverpod, Clean Architecture, repository pattern, SQLite, dan GoRouter.

Fitur yang ditambahkan adalah AI Chat Assistant dengan Gemini API. Fitur ini tidak mengirim isi database notes secara otomatis karena notes dapat berisi data pribadi.

Batas implementasi:

- API key tidak boleh ditulis di source code;
- API key disimpan menggunakan `flutter_secure_storage`;
- request harus memiliki timeout dan validasi response;
- domain tidak boleh bergantung pada HTTP atau Flutter;
- API error harus memiliki fallback lokal;
- test tidak boleh membutuhkan API key nyata.

## 2. System Prompt

```text
Kamu adalah asisten Clean Notes yang ramah. Jawab dalam Bahasa Indonesia,
maksimal 3 kalimat, jangan meminta atau mengungkap data pribadi, dan akui jika
tidak mengetahui jawaban.
```

Tujuan prompt system:

1. menetapkan persona assistant;
2. membatasi bahasa dan panjang respons;
3. mencegah permintaan atau pengungkapan data pribadi;
4. mendorong model mengakui keterbatasannya.

## 3. User Prompt

Prompt user berasal dari `TextField` pada halaman chat. Sebelum request:

- input di-`trim()`;
- input kosong ditolak dengan `ArgumentError`;
- API key tidak dimasukkan ke prompt;
- database notes tidak ditempelkan secara otomatis.

Contoh input anonim:

```text
Apa cara sederhana membuat catatan belajar lebih terstruktur?
```

## 4. Output Awal AI

Output awal AI menyarankan pola sederhana berikut:

```dart
const apiKey = 'GEMINI_API_KEY';

final response = await http.post(
  Uri.parse('https://generativelanguage.googleapis.com/...'),
  body: jsonEncode({'contents': [{'parts': [{'text': question}]}]}),
);

return jsonDecode(response.body)['candidates'][0]['content']['parts'][0]['text'];
```

Draft tersebut tidak diterima mentah karena memiliki risiko keamanan dan runtime error.

## 5. Verify dan Keputusan

| Usulan AI | Risiko | Keputusan |
|---|---|---|
| API key sebagai konstanta Dart | Key dapat masuk Git dan APK | Tolak; gunakan secure storage |
| Parsing langsung `candidates[0]` | Response kosong/error dapat menyebabkan exception | Tolak; validasi setiap field |
| Request tanpa timeout | UI dapat menunggu terlalu lama | Tolak; timeout 20 detik |
| API call langsung dari widget | UI terikat HTTP dan sulit diuji | Tolak; gunakan repository/use case |
| Tidak ada fallback | Aplikasi gagal saat offline | Tolak; gunakan `LocalAiFallback` |
| Input user dikirim apa adanya | Whitespace dan input kosong tidak terkendali | Refactor dengan `trim()` dan validasi |

## 6. Implementasi Final

### Data layer

`GeminiAiService` bertugas membuat request HTTPS, membaca key, mengirim system/user prompt, memvalidasi status HTTP, dan mengambil text dari response.

`SecureAiKeyStore` menyimpan key dengan nama internal `clean_notes_ai_api_key`. Tidak ada key nyata di repository.

### Domain layer

`AskAiAssistant` memvalidasi input dan mengatur fallback. Repository AI hanya berupa kontrak:

```dart
abstract interface class AiAssistantRepository {
  Future<String> ask(String question);
}
```

### Presentation layer

`AiChatController` menyimpan messages, loading, dan error. `AiChatPage` menampilkan bubble chat, input, indikator loading, dialog key, label offline, dan banner error.

## 7. Fallback

```text
input valid
    |
    v
remote.ask()
  | sukses -> jawaban Gemini
  | gagal  -> LocalAiFallback -> label Mode offline
```

Fallback berjalan ketika key tidak ada, request timeout, HTTP status gagal, response kosong, atau error jaringan.

## 8. Testing

Test AI dibuat tanpa API key nyata dan tanpa koneksi ke Gemini:

| Test | Bukti |
|---|---|
| Remote sukses | Fake repository mengembalikan jawaban AI |
| Input di-trim | Remote menerima pertanyaan tanpa whitespace luar |
| Remote gagal | Fallback lokal dikembalikan |
| Input kosong | `ArgumentError` terjadi sebelum request |
| Key tersedia | Key masuk ke query parameter HTTP |
| System prompt | Body request memiliki `systemInstruction` |
| Parsing response | Text candidate berhasil dibaca |
| Key kosong | Service menghasilkan `StateError` |

Hasil keseluruhan project:

```text
flutter analyze -> No issues found!
flutter test    -> All tests passed! (31 tests)
dart format     -> 0 files changed
```

## 9. Refleksi

- **Fitur yang dipilih:** chat assistant karena relevan dengan Clean Notes dan mencakup request, prompt, loading, error, serta fallback.
- **Perlindungan privasi:** key disimpan di secure storage; database notes tidak dikirim otomatis; prompt melarang data pribadi.
- **Fallback:** `LocalAiFallback` memberi jawaban aman dan label `Mode offline` ketika layanan remote gagal.
- **Pelajaran UX:** fitur AI harus memperlihatkan loading, error yang ramah, batas response, dan status offline agar pengguna tidak mengira semua jawaban selalu berasal dari cloud.

## 10. Bukti Tampilan

Screenshot final dibuat dari Flutter widget golden test dengan surface 393 x 852 px. Urutannya mengikuti alur utama fitur:

- `screenshots/01-clean-notes-widget.png` - halaman utama Clean Notes;
- `screenshots/02-ai-assistant-widget.png` - halaman AI Assistant dengan empty state dan input;
- `screenshots/03-ai-api-key-dialog.png` - dialog penyimpanan API key melalui secure storage;
- `screenshots/04-ai-loading.png` - indikator dan label `Memproses...` ketika request masih berjalan;
- `screenshots/05-ai-offline-fallback.png` - jawaban fallback dengan label `Mode offline`.

Capture dilakukan dari widget aplikasi yang sama, menggunakan fake repository/key store dan tanpa API key nyata. Dengan demikian bukti tampilan tidak menimbulkan biaya API dan memperlihatkan konfigurasi key, proses request, serta perilaku offline tanpa mengekspos data sensitif.
