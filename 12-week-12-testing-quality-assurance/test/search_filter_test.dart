import 'package:flutter_test/flutter_test.dart';

import 'package:week12_testing_quality_assurance/features/notes/domain/entities/note.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/usecases/search_notes.dart';

// ---------------------------------------------------------------------------
// Helper: buat daftar catatan dummy
// ---------------------------------------------------------------------------

List<Note> _sampleNotes() => [
  Note(
    title: 'Belajar Flutter',
    body: 'Dart dan widget',
    updatedAt: DateTime(2026, 11, 1),
  ),
  Note(
    title: 'Resep Nasi Goreng',
    body: 'Bumbu rahasia',
    updatedAt: DateTime(2026, 11, 2),
  ),
  Note(
    title: 'flutter tips & tricks',
    body: 'lowercase flutter',
    updatedAt: DateTime(2026, 11, 3),
  ),
  Note(
    title: 'Clean Architecture',
    body: 'layer domain',
    updatedAt: DateTime(2026, 11, 4),
  ),
  Note(
    title: 'Belanja minggu ini',
    body: 'susu, telur',
    updatedAt: DateTime(2026, 11, 5),
  ),
];

void main() {
  final searcher = const SearchNotes();

  group('filterNotes â€” unit pure function', () {
    test('query kosong â†’ semua catatan dikembalikan', () {
      final notes = _sampleNotes();
      final result = filterNotes(notes, '');
      expect(result, hasLength(notes.length));
    });

    test('query spasi saja â†’ semua catatan dikembalikan', () {
      final notes = _sampleNotes();
      final result = filterNotes(notes, '   ');
      expect(result, hasLength(notes.length));
    });

    test('query cocok satu judul â†’ 1 catatan', () {
      final result = filterNotes(_sampleNotes(), 'nasi goreng');
      expect(result, hasLength(1));
      expect(result.first.title, 'Resep Nasi Goreng');
    });

    test(
      'filter abaikan huruf besar/kecil â†’ 2 catatan mengandung "flutter"',
      () {
        final result = filterNotes(_sampleNotes(), 'flutter');
        expect(result, hasLength(2));
        final titles = result.map((n) => n.title.toLowerCase()).toList();
        expect(titles.every((t) => t.contains('flutter')), isTrue);
      },
    );

    test('query tidak cocok sama sekali â†’ list kosong', () {
      final result = filterNotes(_sampleNotes(), 'zzz-tidak-ada');
      expect(result, isEmpty);
    });

    test('query partial cocok â†’ catatan ditemukan', () {
      final result = filterNotes(_sampleNotes(), 'Bela');
      // Cocok: "Belajar Flutter" dan "Belanja minggu ini"
      expect(result, hasLength(2));
    });
  });

  group('SearchNotes use case', () {
    test('call dengan query valid â†’ failure null', () {
      final result = searcher.call(_sampleNotes(), 'clean');
      expect(result.failure, isNull);
      expect(result.results, hasLength(1));
    });

    test('call dengan query kosong â†’ semua hasil, failure null', () {
      final notes = _sampleNotes();
      final result = searcher.call(notes, '');
      expect(result.failure, isNull);
      expect(result.results, hasLength(notes.length));
    });

    test('call dengan list kosong â†’ results kosong, failure null', () {
      final result = searcher.call([], 'flutter');
      expect(result.failure, isNull);
      expect(result.results, isEmpty);
    });

    test('hasil filter tidak mengubah list asli', () {
      final notes = _sampleNotes();
      final original = List<Note>.from(notes);
      searcher.call(notes, 'flutter');
      expect(notes, hasLength(original.length));
    });
  });
}
