import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'auth_screen.dart';
import 'home_shell.dart';

/// Shows the app when signed in, the login/sign-up screen otherwise.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Stream<User?> _stream; // created once so rebuilds don't resubscribe

  @override
  void initState() {
    super.initState();
    _stream = context.read<AuthState>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: ErrorView(
              message: 'Could not check your login status.',
              onRetry: () => setState(() {
                _stream = context.read<AuthState>().authStateChanges;
              }),
            ),
          );
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingView());
        }
        return snap.data == null ? const AuthScreen() : const HomeShell();
      },
    );
  }
}
