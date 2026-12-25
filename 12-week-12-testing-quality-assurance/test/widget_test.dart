import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:week12_testing_quality_assurance/core/providers.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/entities/note.dart';
import 'package:week12_testing_quality_assurance/features/notes/presentation/pages/notes_page.dart';

class _TestNoteListNotifier extends NoteListNotifier {
  _TestNoteListNotifier({this.initialNotes = const []});

  final List<Note> initialNotes;

  @override
  Future<List<Note>> build() async => initialNotes;

  @override
  Future<String?> add(String title, String body) async {
    state = AsyncData([
      ...state.valueOrNull ?? const [],
      Note(title: title, body: body, updatedAt: DateTime(2026)),
    ]);
    return null;
  }
}

class _ErrorNoteListNotifier extends NoteListNotifier {
  @override
  Future<List<Note>> build() async => throw StateError('database unavailable');
}

void main() {
  test('Note dirty default adalah false', () {
    final note = Note(title: 'Test', updatedAt: DateTime(2026));
    expect(note.dirty, false);
  });

  test('Note copyWith mengubah field yang diminta', () {
    final note = Note(id: 1, title: 'A', updatedAt: DateTime(2026));
    final copy = note.copyWith(title: 'B', dirty: true);
    expect(copy.title, 'B');
    expect(copy.dirty, true);
    expect(copy.id, 1);
  });

  testWidgets('empty state tampil saat judul tidak ditemukan', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteListProvider.overrideWith(_TestNoteListNotifier.new),
          searchQueryProvider.overrideWith((ref) => 'zzz'),
          dirtyCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.textContaining('Tidak ada catatan dengan judul'),
      findsOneWidget,
    );
    expect(find.textContaining('"zzz"'), findsOneWidget);
  });

  testWidgets('pengguna dapat menambah catatan dari dialog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteListProvider.overrideWith(_TestNoteListNotifier.new),
          dirtyCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-note-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-title-field')),
      'Catatan QA',
    );
    await tester.enterText(
      find.byKey(const Key('note-body-field')),
      'Diuji melalui widget test',
    );
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    expect(find.text('Catatan QA'), findsOneWidget);
  });

  testWidgets('menampilkan error ketika pemuatan notes gagal', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteListProvider.overrideWith(_ErrorNoteListNotifier.new),
          dirtyCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Error:'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
