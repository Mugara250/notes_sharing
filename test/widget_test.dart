import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notes_sharing/theme/app_theme.dart';
import 'package:notes_sharing/widgets/empty_view.dart';

void main() {
  testWidgets('EmptyView renders under the app theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: EmptyView(message: 'Nothing here')),
      ),
    );
    expect(find.text('Nothing here'), findsOneWidget);
  });
}
