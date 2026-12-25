import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:week12_testing_quality_assurance/core/providers.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/entities/note.dart';
import 'package:week12_testing_quality_assurance/features/notes/presentation/pages/notes_page.dart';

class _IntegrationNoteNotifier extends NoteListNotifier {
  @override
  Future<List<Note>> build() async => const [];

  @override
  Future<String?> add(String title, String body) async {
    state = AsyncData([
      ...state.valueOrNull ?? const [],
      Note(title: title, body: body, updatedAt: DateTime(2026)),
    ]);
    return null;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur utama: tambah catatan hingga tampil di daftar', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteListProvider.overrideWith(_IntegrationNoteNotifier.new),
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
      'Catatan integrasi',
    );
    await tester.enterText(
      find.byKey(const Key('note-body-field')),
      'Alur utama berhasil',
    );
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    expect(find.text('Catatan integrasi'), findsOneWidget);
    expect(find.text('25 Dec 2026, 00:00'), findsOneWidget);
  });
}
