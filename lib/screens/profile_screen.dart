import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../state/course_state.dart';
import '../state/notes_state.dart';
import '../state/theme_state.dart';
import '../theme/spacing.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/note_card.dart';
import '../widgets/section_header.dart';
import 'note_actions.dart';
import 'note_detail_screen.dart';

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
    final notes = context.watch<NotesState>();
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'Student';
    final points = user == null ? 0 : notes.pointsFor(user.uid);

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
          const SizedBox(height: Spacing.md),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.bolt_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                notes.loading ? '… points' : '$points points',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: const Text(
                '10 points for every note you share (hidden notes earn none)',
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          const SectionHeader(title: 'Appearance'),
          const _ThemeToggle(),
          const SizedBox(height: Spacing.lg),
          const SectionHeader(title: 'My notes'),
          _MyNotes(uid: user?.uid),
          const SizedBox(height: Spacing.lg),
          const SectionHeader(title: 'Top contributors'),
          const _Leaderboard(),
          const SizedBox(height: Spacing.xl),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthState>().signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeState>();
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.brightness_auto_rounded),
            label: Text('System'),
          ),
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_rounded),
            label: Text('Light'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_rounded),
            label: Text('Dark'),
          ),
        ],
        selected: {theme.mode},
        onSelectionChanged: (s) => context.read<ThemeState>().setMode(s.first),
      ),
    );
  }
}

/// Loading / error / empty handling shared by the notes-based sections.
Widget _notesSection(
  NotesState state, {
  required bool empty,
  required String emptyMessage,
  required IconData emptyIcon,
  required Widget Function() content,
}) {
  const height = 200.0;
  if (state.loading) {
    return const SizedBox(height: height, child: LoadingView());
  }
  if (state.error != null) {
    return SizedBox(
      height: height,
      child: ErrorView(message: state.error!, onRetry: state.retry),
    );
  }
  if (empty) {
    return SizedBox(
      height: height,
      child: EmptyView(icon: emptyIcon, message: emptyMessage),
    );
  }
  return content();
}

/// The user's own notes, including ones hidden by reports.
class _MyNotes extends StatelessWidget {
  const _MyNotes({required this.uid});

  final String? uid;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();
    final courses = context.watch<CourseState>();
    final notes = uid == null ? const [] : state.notesByAuthor(uid!);
    return _notesSection(
      state,
      empty: notes.isEmpty,
      emptyMessage: "You haven't shared any notes yet.",
      emptyIcon: Icons.note_alt_rounded,
      content: () => Column(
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => confirmAndDeleteNote(context, r.note),
                icon: const Icon(Icons.delete_rounded),
                label: const Text('Delete'),
              ),
            ),
            const SizedBox(height: Spacing.xs),
          ],
        ],
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<NotesState>();
    final top = state.topContributors();
    return _notesSection(
      state,
      empty: top.isEmpty,
      emptyMessage: 'No contributors yet. Share a note to get on the board!',
      emptyIcon: Icons.leaderboard_rounded,
      content: () => Card(
        child: Column(
          children: [
            for (var i = 0; i < top.length; i++)
              ListTile(
                leading: CircleAvatar(
                  radius: Spacing.lg,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    '${i + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                title: Text(top[i].name),
                trailing: Text(
                  '${top[i].points} pts',
                  style: theme.textTheme.titleSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
