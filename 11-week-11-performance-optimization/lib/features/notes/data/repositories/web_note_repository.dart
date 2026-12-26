import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';

import '../../../../core/failures.dart';

/// Lightweight Web fallback used only when SQLite is unavailable in browsers.
class WebNoteRepository implements NoteRepository {
  WebNoteRepository()
    : _notes = [
        Note(
          id: 1,
          title: 'Belajar Flutter',
          body: 'Widget dan state management',
          updatedAt: DateTime(2026, 12, 1),
          dirty: true,
        ),
        Note(
          id: 2,
          title: 'Catatan Kuliah',
          body: 'Ringkasan materi minggu ini',
          updatedAt: DateTime(2026, 12, 2),
          dirty: true,
        ),
        Note(
          id: 3,
          title: 'Daftar Belanja',
          body: 'Susu dan buah',
          updatedAt: DateTime(2026, 12, 3),
        ),
      ];

  final List<Note> _notes;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async =>
      (notes: List<Note>.unmodifiable(_notes), failure: null);

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    final note = Note(
      id: _notes.length + 1,
      title: title,
      body: body,
      updatedAt: DateTime.now(),
      dirty: true,
    );
    _notes.insert(0, note);
    return (note: note, failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> updateNote(Note note) async {
    final updated = note.copyWith(dirty: true, updatedAt: DateTime.now());
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index >= 0) _notes[index] = updated;
    return (note: updated, failure: null);
  }

  @override
  Future<({bool success, Failure? failure})> deleteNote(int id) async {
    _notes.removeWhere((note) => note.id == id);
    return (success: true, failure: null);
  }

  @override
  Future<({int count, Failure? failure})> countDirty() async =>
      (count: _notes.where((note) => note.dirty).length, failure: null);

  @override
  Future<({bool success, Failure? failure})> markAllSynced() async {
    for (var i = 0; i < _notes.length; i++) {
      _notes[i] = _notes[i].copyWith(dirty: false);
    }
    return (success: true, failure: null);
  }
}
