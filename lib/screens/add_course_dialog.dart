import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/course_state.dart';
import '../theme/spacing.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

class AddCourseDialog extends StatefulWidget {
  const AddCourseDialog({super.key});

  @override
  State<AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  bool _saving = false; // ephemeral
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await context.read<CourseState>().addCourse(
      _code.text,
      _name.text,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add course', style: theme.textTheme.titleLarge),
              const SizedBox(height: Spacing.lg),
              AppTextField(
                key: const ValueKey('courseCode'),
                label: 'Course code (e.g. CS101)',
                controller: _code,
                prefixIcon: Icons.tag_rounded,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.isEmpty) return 'Please enter the course code.';
                  if (s.length > 12) {
                    return 'Course code must be 12 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: Spacing.lg),
              AppTextField(
                key: const ValueKey('courseName'),
                label: 'Course name',
                controller: _name,
                prefixIcon: Icons.school_rounded,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.isEmpty) return 'Please enter the course name.';
                  if (s.length > 60) {
                    return 'Course name must be 60 characters or fewer.';
                  }
                  return null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: Spacing.md),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: Spacing.xl),
              PrimaryButton(
                label: 'Add course',
                loading: _saving,
                onPressed: _save,
              ),
              const SizedBox(height: Spacing.sm),
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
