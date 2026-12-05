import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../theme/spacing.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Login / sign-up. AuthGate swaps this out once a user is signed in.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false; // ephemeral: which mode the form is in

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthState>();
    final ok = _signUp
        ? await auth.signUp(_name.text, _email.text, _password.text)
        : await auth.signIn(_email.text, _password.text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(auth.error ?? '')));
    }
  }

  void _toggleMode() {
    context.read<AuthState>().clearError();
    setState(() => _signUp = !_signUp);
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.select<AuthState, bool>((a) => a.busy);
    return Scaffold(
      appBar: AppBar(title: const Text('Notes Sharing')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: Spacing.xxl * 2,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: Spacing.lg),
                    Text(
                      _signUp ? 'Create your account' : 'Welcome back',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      _signUp
                          ? 'Share and discover lecture notes.'
                          : 'Log in to see your course notes.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Spacing.xl),
                    if (_signUp) ...[
                      AppTextField(
                        key: const ValueKey('nameField'),
                        label: 'Display name',
                        controller: _name,
                        prefixIcon: Icons.person_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return 'Please enter your name.';
                          if (s.length < 2) {
                            return 'Name must be at least 2 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: Spacing.lg),
                    ],
                    AppTextField(
                      key: const ValueKey('emailField'),
                      label: 'Email',
                      controller: _email,
                      prefixIcon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        if (s.isEmpty) return 'Please enter your email.';
                        if (!_emailPattern.hasMatch(s)) {
                          return 'Enter a valid email, e.g. name@example.com.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      key: const ValueKey('passwordField'),
                      label: 'Password',
                      controller: _password,
                      obscure: true,
                      prefixIcon: Icons.lock_rounded,
                      textInputAction: TextInputAction.done,
                      validator: (v) {
                        final s = v ?? '';
                        if (s.isEmpty) return 'Please enter your password.';
                        if (_signUp && s.length < 6) {
                          return 'Password must be at least 6 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: Spacing.xl),
                    PrimaryButton(
                      label: _signUp ? 'Sign up' : 'Log in',
                      loading: busy,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: Spacing.sm),
                    TextButton(
                      onPressed: busy ? null : _toggleMode,
                      child: Text(
                        _signUp
                            ? 'Already have an account? Log in'
                            : "New here? Create an account",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
