import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/course_state.dart';
import '../state/notes_state.dart';
import '../theme/spacing.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/note_card.dart';
import '../widgets/search_field.dart';
import 'note_detail_screen.dart';

class TopNotesScreen extends StatefulWidget {
  const TopNotesScreen({super.key});

  @override
  State<TopNotesScreen> createState() => _TopNotesScreenState();
}

class _TopNotesScreenState extends State<TopNotesScreen> {
  String _query = ''; // ephemeral, already debounced by SearchField

  void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.info_outline_rounded),
        title: const Text('How notes are ranked'),
        content: const Text(
          'Notes are ranked by a fair score, not just the average. A note '
          'with only a few ratings is pulled toward the average of all '
          'ratings, so one 5-star rating cannot beat a note with fifty '
          '4.8 ratings. The more people rate a note, the more its own '
          'average counts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();
    final courses = context.watch<CourseState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Top Notes'),
        actions: [
          IconButton(
            tooltip: 'How ranking works',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.sm,
              Spacing.lg,
              Spacing.sm,
            ),
            child: SearchField(onChanged: (q) => setState(() => _query = q)),
          ),
          Expanded(child: _body(context, state, courses)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, NotesState state, CourseState courses) {
    if (state.loading) return const LoadingView();
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: state.retry);
    }
    if (state.topNotes.isEmpty) {
      return const EmptyView(
        icon: Icons.emoji_events_rounded,
        message: 'No notes have been shared yet. Share one from a course!',
      );
    }
    final notes = state.topNotesMatching(_query);
    if (notes.isEmpty) {
      return const EmptyView(
        icon: Icons.search_off_rounded,
        message: 'No notes match your search',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(Spacing.lg),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
      itemBuilder: (context, i) {
        final r = notes[i].ranked;
        return NoteCard(
          rank: notes[i].rank,
          title: r.note.title,
          course: courses.byId(r.note.courseId)?.code ?? 'Course',
          week: r.note.week,
          author: r.note.authorName,
          average: r.average,
          ratingCount: r.count,
          thumbnailUrl: r.note.firstImageUrl,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NoteDetailScreen(noteId: r.note.id),
            ),
          ),
        );
      },
    );
  }
}
