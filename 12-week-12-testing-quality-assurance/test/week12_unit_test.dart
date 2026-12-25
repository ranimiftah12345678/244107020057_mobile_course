import 'package:flutter_test/flutter_test.dart';

import 'package:week12_testing_quality_assurance/core/failures.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/entities/note.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/repositories/note_repository.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/usecases/note_usecases.dart';

class _FakeRepository implements NoteRepository {
  _FakeRepository({this.failure});

  final Failure? failure;
  String? receivedTitle;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async =>
      (notes: const <Note>[], failure: failure);

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    receivedTitle = title;
    if (failure != null) return (note: null, failure: failure);
    return (
      note: Note(title: title, body: body, updatedAt: DateTime(2026)),
      failure: null,
    );
  }

  @override
  Future<({Note? note, Failure? failure})> updateNote(Note note) async =>
      (note: note, failure: null);

  @override
  Future<({bool success, Failure? failure})> deleteNote(int id) async =>
      (success: true, failure: null);

  @override
  Future<({int count, Failure? failure})> countDirty() async =>
      (count: 0, failure: null);

  @override
  Future<({bool success, Failure? failure})> markAllSynced() async =>
      (success: true, failure: null);
}

void main() {
  group('AddNote validation and dependency behavior', () {
    test(
      'accepts a trimmed non-empty title and delegates to repository',
      () async {
        final repository = _FakeRepository();

        final result = await AddNote(repository)
            .call(title: '  Belajar Flutter  ', body: 'Testing');

        expect(result.failure, isNull);
        expect(result.note, isNotNull);
        expect(repository.receivedTitle, '  Belajar Flutter  ');
      },
    );

    test(
      'rejects empty and whitespace-only titles without repository access',
      () async {
        final repository = _FakeRepository();

        final empty = await AddNote(repository).call(title: '');
        final spaces = await AddNote(repository).call(title: '   ');

        expect(empty.failure, isA<ValidationFailure>());
        expect(spaces.failure, isA<ValidationFailure>());
        expect(repository.receivedTitle, isNull);
      },
    );

    test('passes repository failure to caller', () async {
      final repository = _FakeRepository(
        failure: const LocalFailure('database unavailable'),
      );

      final result = await AddNote(repository).call(title: 'Catatan');

      expect(result.note, isNull);
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure!.message, 'database unavailable');
    });
  });
}
