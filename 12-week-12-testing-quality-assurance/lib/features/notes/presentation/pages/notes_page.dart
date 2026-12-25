import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers.dart';
import '../../domain/entities/note.dart';

/// The page shell does not subscribe to changing note state. Dynamic parts
/// are isolated below so typing in search does not rebuild the app bar/list
/// actions and a sync state change does not rebuild the note list.
class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clean Notes'),
        actions: const [_AiAssistantButton(), _SyncStatusButton()],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: _SearchField(),
        ),
      ),
      body: const _NotesList(),
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton(
          key: const Key('add-note-button'),
          onPressed: () => _showAddDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _AddNoteDialog(),
    );
  }
}

class _AiAssistantButton extends StatelessWidget {
  const _AiAssistantButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.auto_awesome_outlined),
      tooltip: 'AI Assistant',
      onPressed: () => context.push('/ai'),
    );
  }
}

class _SyncStatusButton extends ConsumerWidget {
  const _SyncStatusButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirtyAsync = ref.watch(dirtyCountProvider);
    final isSyncing = ref.watch(
      syncProvider.select((state) => state.isLoading),
    );

    return dirtyAsync.when(
      data: (count) => count > 0
          ? Badge(
              label: Text('$count'),
              child: IconButton(
                icon: const Icon(Icons.cloud_upload_outlined),
                tooltip: 'Sync catatan',
                onPressed: isSyncing
                    ? null
                    : () => ref.read(syncProvider.notifier).sync(),
              ),
            )
          : IconButton(
              icon: const Icon(Icons.cloud_done_outlined),
              tooltip: 'Semua tersync',
              onPressed: null,
            ),
      loading: () => const SizedBox(
        width: 48,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Cari judul catatan…',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () =>
                      ref.read(searchQueryProvider.notifier).state = '',
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) =>
            ref.read(searchQueryProvider.notifier).state = value,
      ),
    );
  }
}

class _NotesList extends ConsumerWidget {
  const _NotesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredNotesProvider);
    final query = ref.watch(searchQueryProvider);

    return filteredAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: $error'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(noteListProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
      data: (notes) {
        if (notes.isEmpty) {
          return _EmptyNotesState(
            isSearching: query.trim().isNotEmpty,
            query: query,
          );
        }
        return ListView.separated(
          itemCount: notes.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final note = notes[index];
            return _NoteTile(
              note: note,
              onTap: () => context.go('/note/${note.id}'),
              onDelete: () => _confirmDelete(context, ref, note),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text(
          '"${note.title.isEmpty ? '(tanpa judul)' : note.title}" akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && note.id != null) {
      await ref.read(noteListProvider.notifier).delete(note.id!);
    }
  }
}

class _EmptyNotesState extends StatelessWidget {
  const _EmptyNotesState({required this.isSearching, required this.query});

  final bool isSearching;
  final String query;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.note_add_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            isSearching
                ? 'Tidak ada catatan dengan judul\n"$query"'
                : 'Belum ada catatan.\nTap + untuk menambah.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AddNoteDialog extends ConsumerStatefulWidget {
  const _AddNoteDialog();

  @override
  ConsumerState<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends ConsumerState<_AddNoteDialog> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan Baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('note-title-field'),
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Judul'),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('note-body-field'),
            controller: _bodyCtrl,
            decoration: const InputDecoration(labelText: 'Isi'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          key: const Key('save-note-button'),
          onPressed: _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    Navigator.pop(context);
    final error = await ref.read(noteListProvider.notifier).add(title, body);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    }
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy, HH:mm')
        .format(note.updatedAt.toLocal());
    return ListTile(
      title: Row(
        children: [
          Expanded(
            child: Text(
              note.title.isEmpty ? '(tanpa judul)' : note.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (note.dirty)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'belum sync',
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
        ],
      ),
      subtitle: Text(dateStr, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
    );
  }
}
