# AI Challenge - Week 10

## Checklist

- [x] Satu fitur AI terintegrasi: AI Chat Assistant.
- [x] System prompt dan user prompt didokumentasikan.
- [x] Output awal AI dan keputusan refactor dicatat.
- [x] API key tidak disimpan di source code.
- [x] Secure storage digunakan untuk key.
- [x] Request memiliki timeout dan validasi response.
- [x] Fallback lokal tersedia saat API gagal.
- [x] Risiko privasi, biaya, dan error dijelaskan di README.
- [x] Test tidak membutuhkan API key nyata.
- [x] `flutter analyze` bersih dan seluruh test lulus.
- [x] Screenshot alur utama AI dilampirkan dengan viewport Android: halaman utama, empty state, dialog key, loading, dan fallback offline.

## Risiko Utama

| Risiko | Mitigasi |
|---|---|
| Key bocor | `flutter_secure_storage`, tidak ada key di Git |
| Data pribadi bocor | Notes tidak dikirim otomatis, system prompt membatasi privasi |
| Biaya meningkat | Request manual, max output 256 token |
| API down | Local fallback dan label offline |
| Response tidak valid | Status HTTP dan struktur JSON divalidasi |

Detail lengkap ada di [`ai-log.md`](ai-log.md) dan [`../README.md`](../README.md).

## Bukti Visual

- [`screenshots/01-clean-notes-widget.png`](screenshots/01-clean-notes-widget.png)
- [`screenshots/02-ai-assistant-widget.png`](screenshots/02-ai-assistant-widget.png)
- [`screenshots/03-ai-api-key-dialog.png`](screenshots/03-ai-api-key-dialog.png)
- [`screenshots/04-ai-loading.png`](screenshots/04-ai-loading.png)
- [`screenshots/05-ai-offline-fallback.png`](screenshots/05-ai-offline-fallback.png)
