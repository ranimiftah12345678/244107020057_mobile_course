# Minggu 8 — Mid-Project Review & Code Review

| | |
|---|---|
| **Nama** | Rani Miftahus Saadah |
| **NIM** | 244107020057 |
| **Kelas** | TI_3F |
| **Project yang direview** | `07-week-7-clean-architecture` |
| **Branch integrasi** | `develop` |

## Tujuan

Week 8 digunakan untuk mereview project Week 5–7, bukan membuat aplikasi baru. Kegiatannya adalah audit Git, Issue, branch feature, Pull Request, peer review, perbaikan, verifikasi mesin, dan dokumentasi AI.

## Peta Issue dan Pull Request

| Item | Status | Bukti |
|---|---|---|
| Issue #1 — Validasi judul kosong | Closed setelah PR #2 | [Issue #1](https://github.com/ranimiftah12345678/244107020057_mobile_course/issues/1) |
| PR #2 — validasi judul + test | Merged ke `develop` | [PR #2](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/2) |
| PR #4 — tindak lanjut komentar review | Merged ke `develop` | [PR #4](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/4) |
| Merge terakhir | `29a008d` | [commit merge](https://github.com/ranimiftah12345678/244107020057_mobile_course/commit/29a008d38ecc56e80dc5c5e48a5f94d5fc2b3afc) |

## Urutan Praktikum

`Audit repository → feature/notes-validation-review → commit b2c58ea → PR #2 → review teman → fix/notes-validation-review → commit 2d4f886 → PR #4 → merge 29a008d`

### Praktikum 1 — Audit repository

Perintah yang digunakan:

```text
git log --oneline -15
git branch -a
git status
```

Hasil audit: `main` dan `develop` dipisahkan, fitur dikerjakan pada branch `feature/*` atau `fix/*`, dan PR diarahkan ke `develop`.

### Praktikum 2 — PR kecil

PR #2 berisi satu perubahan logis: menambahkan `ValidationFailure`, menolak judul kosong/spasi di `AddNote`, dan menambahkan tiga unit test validasi.

```text
b2c58ea feat(notes): validasi judul kosong + test
```

## Peer Review Teman

Reviewer **nevita275** memberikan review pada PR #2 tanggal 18 Desember 2026. Komentar yang tercatat:

1. Judul valid dengan spasi di awal/akhir sebaiknya dinormalisasi dengan `trim()`.
2. Test judul yang hanya berisi spasi perlu memastikan repository tidak dipanggil.
3. Test judul valid perlu memastikan nilai judul yang dihasilkan sesuai dengan input.

Bukti: [komentar review PR #2](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/2#discussion_r4979846966).

| Syarat codelab | Status |
|---|---:|
| 2 temuan kebenaran | ⚠️ Sebagian tercatat |
| 1 temuan arsitektur | ⚠️ Tidak tercatat formal |
| 1 temuan test | ✅ |
| 1 saran keterbacaan | ⚠️ Tidak tercatat formal |
| Approve/Request changes | ⚠️ Tidak tercatat sebelum merge |

Laporan ini tidak mengklaim komentar yang tidak ada di GitHub.

## Perbaikan Setelah Review

Perbaikan pada branch `fix/notes-validation-review`:

- `AddNote` memakai `title.trim()` sebelum memanggil repository.
- Test whitespace memastikan `repo.called` bernilai `false`.
- Fake repository menyimpan `title` dan `body` untuk diverifikasi.
- `NoteListNotifier` meneruskan `Failure` ke presentation.
- UI menampilkan pesan validasi melalui `SnackBar`.
- README Week 7 diperbarui.

```text
2d4f886 fix(notes): tindak lanjuti hasil review
```

Perbaikan digabung melalui [PR #4](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/4) dengan squash merge ke `develop` pada `29a008d`.

## Bukti Pemeriksaan Mesin

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | No issues found |
| `dart format` file perubahan | 0 file berubah saat check |
| `flutter test` | **18/18 lulus** |

Perintah dijalankan dari folder Week 7:

```text
flutter analyze
dart format --set-exit-if-changed .
flutter test
```

## Screenshot

| Bukti | Screenshot |
|---|---|
| Empty state | ![empty state](screenshots/01-empty.jpg) |
| Dialog tambah catatan | ![add dialog](screenshots/02-add-dialog.jpg) |
| Daftar catatan | ![notes list](screenshots/03-notes-list.jpg) |
| Detail catatan | ![detail](screenshots/04-detail.jpg) |
| `flutter analyze` | ![analyze](screenshots/05-flutter-analyze.png) |
| `flutter test` (arsip sebelum test validasi) | ![test archive](screenshots/06-flutter-test-archive.png) |

Bukti Issue, PR, review, dan merge tersedia langsung melalui [Issue #1](https://github.com/ranimiftah12345678/244107020057_mobile_course/issues/1), [PR #2](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/2), dan [PR #4](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/4). Hasil terbaru `flutter test` **18/18 lulus** dicatat dari output terminal aktual; screenshot terbaru untuk hasil itu belum tersedia sebagai file gambar.

## AI Review

AI dipakai sebagai reviewer awal, bukan pengganti reviewer teman. Prompt, verifikasi, dan keputusan teknis dicatat di [`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md) dan [`docs/ai_challenge.md`](docs/ai_challenge.md).

## Status Definition of Done

- ✅ Project yang direview adalah project Week 5–7.
- ✅ Branch feature dibuat dari `develop` dan PR diarahkan ke `develop`.
- ✅ Ada Issue dan PR kecil dengan commit konvensional.
- ✅ Ada review teman yang tercatat di GitHub.
- ✅ Komentar review ditindaklanjuti melalui PR lanjutan.
- ✅ `flutter analyze` bersih dan `flutter test` 18/18 lulus.
- ✅ Prompt AI dan keputusan teknis didokumentasikan.
- ⚠️ PR #4 di-merge tanpa re-review kedua dan tanpa status formal Approve/Request changes.

## Kesimpulan

Week 7 sudah memiliki validasi judul, test, penanganan error sampai UI, dan bukti pemeriksaan mesin. Week 8 mendokumentasikan alur Issue → PR → peer review → perbaikan → PR lanjutan → merge, termasuk keterbatasan proses yang benar-benar terjadi.

## Status Laporan

| Pemeriksaan | Status | Catatan |
|---|---|---|
| Audit repository dan branch | Selesai | `main`, `develop`, feature/fix branch dicatat |
| Issue dan Pull Request | Selesai | Issue #1, PR #2, dan PR #4 terdokumentasi |
| Peer review dan tindak lanjut | Selesai dengan catatan | Keterbatasan proses review dicatat terbuka |
| `flutter analyze` | PASS menurut laporan | No issues found |
| `flutter test` | PASS menurut laporan | 18/18 test lulus |
| Re-review formal setelah PR lanjutan | Belum lengkap | Dicatat sebagai keterbatasan proses |
