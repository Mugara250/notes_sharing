import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../state/notes_state.dart';
import '../theme/spacing.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/note_card.dart';
import '../widgets/section_header.dart';
import 'note_detail_screen.dart';
import 'share_note_screen.dart';

class CourseNotesScreen extends StatefulWidget {
  const CourseNotesScreen({super.key, required this.course});

  final Course course;

  @override
  State<CourseNotesScreen> createState() => _CourseNotesScreenState();
}

class _CourseNotesScreenState extends State<CourseNotesScreen> {
  static const _weeks = 20;
  int? _week; // ephemeral filter; null = all weeks

  Future<void> _share() async {
    final shared = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ShareNoteScreen(course: widget.course)),
    );
    if (shared == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Note shared!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.course.code)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _share,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Share note'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.sm,
              Spacing.lg,
              0,
            ),
            child: SectionHeader(title: widget.course.name),
          ),
          _weekFilter(),
          Expanded(child: _body(state)),
        ],
      ),
    );
  }

  Widget _weekFilter() {
    return SizedBox(
      height: Spacing.xxl + Spacing.lg,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.sm,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Spacing.sm),
            child: ChoiceChip(
              label: const Text('All'),
              selected: _week == null,
              onSelected: (_) => setState(() => _week = null),
            ),
          ),
          for (var w = 1; w <= _weeks; w++)
            Padding(
              padding: const EdgeInsets.only(right: Spacing.sm),
              child: ChoiceChip(
                label: Text('Week $w'),
                selected: _week == w,
                onSelected: (_) => setState(() => _week = w),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body(NotesState state) {
    if (state.loading) return const LoadingView();
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: state.retry);
    }
    final notes = state.notesForCourse(widget.course.id, week: _week);
    if (notes.isEmpty) {
      return EmptyView(
        icon: Icons.note_alt_rounded,
        message: _week == null
            ? 'No notes for this course yet. Be the first to share one!'
            : 'No notes for week $_week yet.',
        actionLabel: _week == null ? null : 'Show all weeks',
        onAction: _week == null ? null : () => setState(() => _week = null),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.lg,
        Spacing.lg,
        Spacing.xxl * 3,
      ),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
      itemBuilder: (context, i) {
        final r = notes[i];
        return NoteCard(
          title: r.note.title,
          course: widget.course.code,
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
