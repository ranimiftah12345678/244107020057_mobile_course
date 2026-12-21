import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:week11_performance_optimization/core/providers.dart';
import 'package:week11_performance_optimization/features/notes/domain/entities/note.dart';
import 'package:week11_performance_optimization/features/notes/presentation/pages/notes_page.dart';

class _TestNoteListNotifier extends NoteListNotifier {
  @override
  Future<List<Note>> build() async => [
    Note(
      title: 'Belajar Flutter',
      body: 'Unit test',
      updatedAt: DateTime(2026, 11, 14),
    ),
  ];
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
}
