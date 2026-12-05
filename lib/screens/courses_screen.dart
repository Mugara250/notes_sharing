import 'package:material_ui/material_ui.dart';

import '../widgets/empty_view.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: const EmptyView(
        icon: Icons.school_rounded,
        message: 'No courses yet. They will show up here.',
      ),
    );
  }
}
