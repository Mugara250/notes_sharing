import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../state/course_state.dart';
import '../state/notes_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/note_card.dart';
import '../widgets/section_header.dart';
import 'note_detail_screen.dart';
import '../theme/spacing.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Stream<User?> _user = context.read<AuthState>().userChanges;

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the profile changes, e.g. the name saved after sign-up.
    return StreamBuilder<User?>(
      stream: _user,
      initialData: context.read<AuthState>().currentUser,
      builder: (context, snap) => _build(context, snap.data),
    );
  }

  Widget _build(BuildContext context, User? user) {
    final theme = Theme.of(context);
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'Student';
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: Spacing.xl + Spacing.xs,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: Spacing.xs),
                        Text(
                          user?.email ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.xl),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthState>().signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
          ),
          const SizedBox(height: Spacing.xl),
          const SectionHeader(title: 'My notes'),
          _MyNotes(uid: user?.uid),
        ],
      ),
    );
  }
}

/// The user's own notes, including ones hidden by reports.
class _MyNotes extends StatelessWidget {
  const _MyNotes({required this.uid});

  final String? uid;

  static const double _stateHeight = 200;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();
    final courses = context.watch<CourseState>();
    if (state.loading) {
      return const SizedBox(height: _stateHeight, child: LoadingView());
    }
    if (state.error != null) {
      return SizedBox(
        height: _stateHeight,
        child: ErrorView(message: state.error!, onRetry: state.retry),
      );
    }
    final notes = uid == null ? const [] : state.notesByAuthor(uid!);
    if (notes.isEmpty) {
      return const SizedBox(
        height: _stateHeight,
        child: EmptyView(
          icon: Icons.note_alt_rounded,
          message: "You haven't shared any notes yet.",
        ),
      );
    }
    return Column(
      children: [
        for (final r in notes) ...[
          NoteCard(
            title: r.note.title,
            course: courses.byId(r.note.courseId)?.code ?? 'Course',
            week: r.note.week,
            author: r.note.authorName,
            average: r.average,
            ratingCount: r.count,
            thumbnailUrl: r.note.firstImageUrl,
            hiddenForReview: r.hidden,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NoteDetailScreen(noteId: r.note.id),
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
        ],
      ],
    );
  }
}
