import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'repositories/auth_repository.dart';
import 'repositories/course_repository.dart';
import 'repositories/note_repository.dart';
import 'repositories/photo_repository.dart';
import 'screens/auth_gate.dart';
import 'screens/signed_in_providers.dart';
import 'state/auth_state.dart';
import 'state/theme_state.dart';
import 'theme/app_brand.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NotesSharingApp());
}

class NotesSharingApp extends StatelessWidget {
  const NotesSharingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(create: (_) => AuthRepository()),
        Provider<CourseRepository>(create: (_) => CourseRepository()),
        Provider<NoteRepository>(create: (_) => NoteRepository()),
        Provider<PhotoRepository>(create: (_) => PhotoRepository()),
        ChangeNotifierProvider<ThemeState>(create: (_) => ThemeState()),
        ChangeNotifierProvider<AuthState>(
          create: (c) => AuthState(c.read<AuthRepository>()),
        ),
      ],
      child: Consumer<ThemeState>(
        builder: (context, theme, _) => MaterialApp(
          title: AppBrand.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          builder: (context, child) => SignedInProviders(child: child),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
