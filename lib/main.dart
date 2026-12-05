import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'widgets/empty_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NotesSharingApp());
}

class NotesSharingApp extends StatelessWidget {
  const NotesSharingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes Sharing',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: const Text('Notes Sharing')),
        body: const EmptyView(
          icon: Icons.menu_book_rounded,
          message: 'Nothing here yet.',
        ),
      ),
    );
  }
}
