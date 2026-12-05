import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../models/ranked_note.dart';
import '../state/auth_state.dart';
import '../state/course_state.dart';
import '../state/note_editor_state.dart';
import '../state/notes_state.dart';
import '../theme/spacing.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/star_rating.dart';
import 'photo_viewer_screen.dart';
import 'report_dialog.dart';
import 'share_note_screen.dart';

/// Live view of one note, looked up by id so edits show up immediately.
class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();
    final uid = context.read<AuthState>().currentUser?.uid;
    final found = state.rankedNote(noteId);
    // Hidden notes are only visible to their author.
    final ranked =
        found != null && (!found.hidden || found.note.authorId == uid)
        ? found
        : null;
    final isAuthor = ranked != null && ranked.note.authorId == uid;
    final canReport = ranked != null && uid != null && !isAuthor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Note'),
        actions: [
          if (isAuthor) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => _edit(context, ranked.note),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_rounded),
              onPressed: () => _delete(context, ranked.note),
            ),
          ],
          if (canReport)
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (_) => _report(context, ranked.note),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'report',
                  child: Row(
                    children: [
                      Icon(Icons.flag_rounded),
                      SizedBox(width: Spacing.md),
                      Text('Report as wrong'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _body(context, state, ranked),
    );
  }

  Widget _body(BuildContext context, NotesState state, RankedNote? ranked) {
    if (state.loading) return const LoadingView();
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: state.retry);
    }
    if (ranked == null) {
      return const EmptyView(
        icon: Icons.note_alt_rounded,
        message: 'This note is no longer available.',
      );
    }
    return _Content(ranked: ranked);
  }

  Future<void> _report(BuildContext context, Note note) async {
    final messenger = ScaffoldMessenger.of(context);
    final notes = context.read<NotesState>();
    final uid = context.read<AuthState>().currentUser?.uid;
    if (uid == null) return;
    void say(String m) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));

    if (notes.hasReported(note.id, uid)) {
      say('You already reported this note.');
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const ReportDialog(),
    );
    if (reason == null) return; // cancelled
    final error = await notes.report(
      noteId: note.id,
      authorId: note.authorId,
      userId: uid,
      reason: reason,
    );
    say(error ?? 'Thanks. Your report was sent.');
  }

  Future<void> _edit(BuildContext context, Note note) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ShareNoteScreen(editing: note)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Note updated.')));
    }
  }

  Future<void> _delete(BuildContext context, Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this note?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await context.read<NoteEditorState>().delete(note.id);
    messenger.hideCurrentSnackBar();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (navigator.canPop()) navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Note deleted.')));
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.ranked});

  final RankedNote ranked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = ranked.note;
    final course = context.read<CourseState>().byId(note.courseId);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(note.createdAt);

    return ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        if (note.imageUrls.isNotEmpty) ...[
          _Gallery(urls: note.imageUrls),
          const SizedBox(height: Spacing.lg),
        ],
        Text(note.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: Spacing.sm),
        Text(
          [if (course != null) course.code, 'Week ${note.week}'].join(' · '),
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            Icon(
              Icons.person_rounded,
              size: Spacing.lg + Spacing.xs,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(
                '${note.authorName} · $date',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            StarRating(value: ranked.average, size: 24),
            const SizedBox(width: Spacing.sm),
            Text(
              ranked.count == 0
                  ? 'No ratings yet'
                  : '${ranked.average.toStringAsFixed(1)} (${ranked.count})',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        _RatingCard(ranked: ranked),
        const SizedBox(height: Spacing.xl),
        SelectableText(note.body, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.urls});

  final List<String> urls;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  int _page = 0; // ephemeral

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Spacing.lg),
          child: SizedBox(
            height: 260,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.urls.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        PhotoViewerScreen(urls: widget.urls, initialIndex: i),
                  ),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.urls[i],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (_, _) =>
                      ColoredBox(color: scheme.surfaceContainerHighest),
                  errorWidget: (_, _, _) => ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: scheme.outline,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.urls.length > 1) ...[
          const SizedBox(height: Spacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.urls.length; i++)
                Container(
                  width: Spacing.sm,
                  height: Spacing.sm,
                  margin: const EdgeInsets.symmetric(
                    horizontal: Spacing.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The signed-in user's own rating: tap a star to rate or change it.
class _RatingCard extends StatefulWidget {
  const _RatingCard({required this.ranked});

  final RankedNote ranked;

  @override
  State<_RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<_RatingCard> {
  bool _saving = false; // ephemeral: blocks double taps

  Future<void> _rate(int stars, String uid) async {
    if (_saving) return;
    setState(() => _saving = true);
    final note = widget.ranked.note;
    final error = await context.read<NotesState>().rate(
      noteId: note.id,
      authorId: note.authorId,
      userId: uid,
      stars: stars,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'Thanks! You rated this $stars★.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uid = context.read<AuthState>().currentUser?.uid;
    final note = widget.ranked.note;
    final isOwn = uid == null || note.authorId == uid;
    final mine = uid == null
        ? null
        : context.watch<NotesState>().ratingBy(note.id, uid);

    final String message;
    if (isOwn) {
      message = "You can't rate your own note.";
    } else if (mine == null) {
      message = 'Tap a star to rate this note.';
    } else {
      message = 'You rated this $mine★. Tap a star to change it.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your rating', style: theme.textTheme.titleMedium),
            const SizedBox(height: Spacing.md),
            Opacity(
              opacity: isOwn ? 0.5 : 1,
              child: StarRating(
                value: (mine ?? 0).toDouble(),
                size: 36,
                onChanged: isOwn || _saving ? null : (s) => _rate(s, uid),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
