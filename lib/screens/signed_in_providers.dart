import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../repositories/course_repository.dart';
import '../repositories/note_repository.dart';
import '../repositories/photo_repository.dart';
import '../state/auth_state.dart';
import '../state/course_state.dart';
import '../state/note_editor_state.dart';
import '../state/notes_state.dart';

/// Provides the Firestore-backed state while a user is signed in.
///
/// Used in `MaterialApp.builder`, so it sits ABOVE the Navigator: every
/// screen, dialog and bottom sheet can read these states without passing
/// them along. Signing out removes the providers, which disposes the states
/// and stops all Firestore listeners; signing in creates fresh ones.
///
/// Register any new state that needs a signed-in user here.
class SignedInProviders extends StatefulWidget {
  const SignedInProviders({super.key, required this.child});

  final Widget? child;

  @override
  State<SignedInProviders> createState() => _SignedInProvidersState();
}

class _SignedInProvidersState extends State<SignedInProviders> {
  late final Stream<User?> _stream;
  late final User? _initial;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthState>();
    _stream = auth.authStateChanges;
    _initial = auth.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      initialData: _initial,
      builder: (context, snap) {
        final user = snap.data;
        final child = widget.child ?? const SizedBox.shrink();
        if (user == null) return child;
        return MultiProvider(
          key: ValueKey(user.uid),
          providers: [
            ChangeNotifierProvider(
              create: (c) => CourseState(c.read<CourseRepository>()),
            ),
            ChangeNotifierProvider(
              create: (c) => NotesState(c.read<NoteRepository>()),
            ),
            ChangeNotifierProvider(
              create: (c) => NoteEditorState(
                c.read<NoteRepository>(),
                c.read<PhotoRepository>(),
              ),
            ),
          ],
          child: child,
        );
      },
    );
  }
}
