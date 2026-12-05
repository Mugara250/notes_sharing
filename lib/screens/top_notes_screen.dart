import 'package:material_ui/material_ui.dart';

import '../widgets/empty_view.dart';

class TopNotesScreen extends StatelessWidget {
  const TopNotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top Notes')),
      body: const EmptyView(
        icon: Icons.emoji_events_rounded,
        message: 'No notes have been shared yet.',
      ),
    );
  }
}
