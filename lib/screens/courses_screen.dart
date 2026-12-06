import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../state/course_state.dart';
import '../state/notes_state.dart';
import '../theme/spacing.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/note_card.dart';
import '../widgets/search_field.dart';
import 'add_course_dialog.dart';
import 'course_notes_screen.dart';
import 'note_detail_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String _query = ''; // ephemeral, already debounced by SearchField

  Future<void> _add(BuildContext context) async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => const AddCourseDialog(),
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Course added.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      floatingActionButton: searching
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add course'),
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
          Expanded(child: searching ? _results(context) : _courses(context)),
        ],
      ),
    );
  }

  Widget _results(BuildContext context) {
    final state = context.watch<NotesState>();
    final courses = context.watch<CourseState>();
    if (state.loading) return const LoadingView();
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: state.retry);
    }
    final notes = state.searchNotes(_query);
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
        final r = notes[i];
        return NoteCard(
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

  Widget _courses(BuildContext context) {
    final state = context.watch<CourseState>();
    if (state.loading) return const LoadingView();
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: state.retry);
    }
    if (state.courses.isEmpty) {
      return EmptyView(
        icon: Icons.school_rounded,
        message: 'No courses yet. Add the first one!',
        actionLabel: 'Add course',
        onAction: () => _add(context),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.sm,
        Spacing.lg,
        Spacing.xxl * 3,
      ),
      itemCount: state.courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
      itemBuilder: (context, i) => _CourseTile(course: state.courses[i]),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.menu_book_rounded,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(course.code, style: theme.textTheme.titleMedium),
        subtitle: Text(course.name),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CourseNotesScreen(course: course),
          ),
        ),
      ),
    );
  }
}
