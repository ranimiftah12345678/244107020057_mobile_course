import '../../../../core/failures.dart';
import '../entities/note.dart';

/// Filter daftar catatan berdasarkan query judul (case-insensitive).
/// Query kosong mengembalikan semua catatan.
List<Note> filterNotes(List<Note> notes, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return notes;
  return notes.where((n) => n.title.toLowerCase().contains(q)).toList();
}

class SearchNotes {
  const SearchNotes();

  /// Mengembalikan subset catatan yang judulnya mengandung [query].
  /// Jika [query] kosong/spasi, kembalikan semua [notes] apa adanya.
  ({List<Note> results, Failure? failure}) call(
    List<Note> notes,
    String query,
  ) {
    try {
      return (results: filterNotes(notes, query), failure: null);
    } catch (e) {
      return (results: const [], failure: LocalFailure('Filter gagal: $e'));
    }
  }
}
