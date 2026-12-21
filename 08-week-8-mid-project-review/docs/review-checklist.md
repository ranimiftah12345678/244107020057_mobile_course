# Review Checklist Week 8

## Identitas

- **Project:** `07-week-7-clean-architecture`
- **Issue:** [#1](https://github.com/ranimiftah12345678/244107020057_mobile_course/issues/1)
- **PR fitur:** [#2](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/2)
- **PR perbaikan:** [#4](https://github.com/ranimiftah12345678/244107020057_mobile_course/pull/4)
- **Reviewer:** `nevita275`
- **Target:** `develop`

## Checklist Codelab

| Syarat | Status | Bukti/catatan |
|---|---:|---|
| 2 temuan kebenaran | ⚠️ Sebagian | Edge case trim tercatat; komentar lain fokus pada test |
| 1 temuan arsitektur | ⚠️ Belum tercatat | Tidak ada komentar arsitektur formal |
| 1 temuan test | ✅ | Repository tidak dipanggil; title valid diverifikasi |
| 1 saran keterbacaan | ⚠️ Belum tercatat | Tidak ada komentar keterbacaan formal |
| Keputusan Approve/Request changes | ⚠️ Tidak tercatat | PR #2 terlanjur di-merge |
| Komentar ditindaklanjuti | ✅ | PR #4, commit `2d4f886` |
| Branch feature → develop | ✅ | PR #2 dan PR #4 |
| Analyze bersih | ✅ | No issues found |
| Test hijau | ✅ | 18/18 lulus |
| Issue dan PR nyata | ✅ | Issue #1, PR #2, PR #4 |

## Komentar dan tindak lanjut

| Komentar reviewer | Tindak lanjut |
|---|---|
| Trim judul valid dengan spasi luar | `AddNote` meneruskan `normalizedTitle` |
| Whitespace tidak boleh memanggil repository | Test mengharapkan `repo.called` bernilai `false` |
| Nilai judul valid harus diverifikasi | Fake repository menyimpan title; test mengecek `Catatan valid` |

## Integritas laporan

PR #4 sudah di-merge tanpa re-review kedua. Status ini ditulis apa adanya agar laporan tidak mengklaim bukti yang tidak ada.
