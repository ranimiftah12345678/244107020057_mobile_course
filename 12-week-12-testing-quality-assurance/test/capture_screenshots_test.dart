import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week12_testing_quality_assurance/core/providers.dart';
import 'package:week12_testing_quality_assurance/features/notes/domain/entities/note.dart';
import 'package:week12_testing_quality_assurance/features/notes/presentation/pages/notes_page.dart';

class _ScreenshotNotifier extends NoteListNotifier {
  _ScreenshotNotifier(this.notes);

  final List<Note> notes;

  @override
  Future<List<Note>> build() async => notes;
}

Future<void> _setUpSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(393, 852);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _renderAndCapture(
  WidgetTester tester, {
  required String fileName,
  required List<Note> notes,
  required int dirtyCount,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        noteListProvider.overrideWith(() => _ScreenshotNotifier(notes)),
        dirtyCountProvider.overrideWith((ref) async => dirtyCount),
      ],
      child: const MaterialApp(home: NotesPage()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await expectLater(
    find.byType(NotesPage),
    matchesGoldenFile('../screenshots/$fileName'),
  );
}

void main() {
  testWidgets('capture before runtime screenshot', (tester) async {
    await _setUpSurface(tester);
    await _renderAndCapture(
      tester,
      fileName: 'before-profile.png',
      dirtyCount: 2,
      notes: [
        Note(
          title: 'Belajar Flutter',
          body: 'Widget dan state management',
          updatedAt: DateTime(2026, 12, 1),
          dirty: true,
        ),
        Note(
          title: 'Catatan Kuliah',
          body: 'Ringkasan materi minggu ini',
          updatedAt: DateTime(2026, 12, 2),
          dirty: true,
        ),
        Note(
          title: 'Daftar Belanja',
          body: 'Susu dan buah',
          updatedAt: DateTime(2026, 12, 3),
        ),
        Note(
          title: 'Ide Project',
          body: 'Optimasi aplikasi mobile',
          updatedAt: DateTime(2026, 12, 4),
        ),
      ],
    );
  });

  testWidgets('capture after runtime screenshot', (tester) async {
    await _setUpSurface(tester);
    await _renderAndCapture(
      tester,
      fileName: 'after-profile.png',
      dirtyCount: 0,
      notes: [
        Note(
          title: 'Clean Notes Week 11',
          body: 'Repository cache aktif',
          updatedAt: DateTime(2026, 12, 25),
        ),
      ],
    );
  });
}
