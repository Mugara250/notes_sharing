import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Asks for an optional reason. Pops with the reason (possibly empty),
/// or null if cancelled.
class ReportDialog extends StatefulWidget {
  const ReportDialog({super.key});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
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
              Text('Report as wrong', style: theme.textTheme.titleLarge),
              const SizedBox(height: Spacing.sm),
              Text(
                'Notes reported by 3 people are hidden for review.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              AppTextField(
                label: 'Reason (optional)',
                controller: _reason,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                validator: (v) => (v?.trim().length ?? 0) > 200
                    ? 'Reason must be 200 characters or fewer.'
                    : null,
              ),
              const SizedBox(height: Spacing.xl),
              PrimaryButton(
                label: 'Send report',
                icon: Icons.flag_rounded,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.of(context).pop(_reason.text.trim());
                  }
                },
              ),
              const SizedBox(height: Spacing.sm),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
