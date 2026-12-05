import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/note.dart';
import '../state/auth_state.dart';
import '../state/note_editor_state.dart';
import '../theme/spacing.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_header.dart';

const int _maxPhotos = 5;
const int _weeks = 20;

/// Share a new note in [course], or edit [editing] (week, title, body only).
class ShareNoteScreen extends StatefulWidget {
  const ShareNoteScreen({super.key, this.course, this.editing})
    : assert(course != null || editing != null);

  final Course? course;
  final Note? editing;

  @override
  State<ShareNoteScreen> createState() => _ShareNoteScreenState();
}

class _ShareNoteScreenState extends State<ShareNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _photos = []; // ephemeral selection
  int? _week;

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    context.read<NoteEditorState>().reset();
    final n = widget.editing;
    if (n != null) {
      _title.text = n.title;
      _body.text = n.body;
      _week = n.week;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 70);
      _addPhotos(picked);
    } catch (_) {
      if (mounted) _snack('Could not open the gallery.');
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final shot = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      if (shot != null) _addPhotos([shot]);
    } catch (_) {
      if (mounted) _snack('Could not open the camera.');
    }
  }

  void _addPhotos(List<XFile> picked) {
    if (!mounted || picked.isEmpty) return;
    final room = _maxPhotos - _photos.length;
    setState(() => _photos.addAll(picked.take(room)));
    if (picked.length > room) {
      _snack('You can add up to $_maxPhotos photos per note.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final editor = context.read<NoteEditorState>();
    final user = context.read<AuthState>().currentUser;
    if (user == null) return;

    final bool ok;
    if (_isEdit) {
      ok = await editor.update(
        widget.editing!.id,
        week: _week!,
        title: _title.text,
        body: _body.text,
      );
    } else {
      final name = (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : 'Student';
      ok = await editor.share(
        courseId: widget.course!.id,
        authorId: user.uid,
        authorName: name,
        week: _week!,
        title: _title.text,
        body: _body.text,
        photoPaths: [for (final p in _photos) p.path],
      );
    }
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editor = context.watch<NoteEditorState>();
    final busy = editor.busy;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Edit note' : 'Share a note')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.course != null)
                    SectionHeader(
                      title: '${widget.course!.code} · ${widget.course!.name}',
                    ),
                  const SizedBox(height: Spacing.sm),
                  DropdownButtonFormField<int>(
                    key: const ValueKey('weekField'),
                    initialValue: _week,
                    decoration: const InputDecoration(
                      labelText: 'Week',
                      prefixIcon: Icon(Icons.calendar_month_rounded),
                    ),
                    items: [
                      for (var w = 1; w <= _weeks; w++)
                        DropdownMenuItem(value: w, child: Text('Week $w')),
                    ],
                    onChanged: busy ? null : (w) => setState(() => _week = w),
                    validator: (w) =>
                        w == null ? 'Please choose a week from 1 to 20.' : null,
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    key: const ValueKey('titleField'),
                    label: 'Title',
                    controller: _title,
                    prefixIcon: Icons.title_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Please enter a title.';
                      if (s.length < 3) {
                        return 'Title must be at least 3 characters.';
                      }
                      if (s.length > 100) {
                        return 'Title must be 100 characters or fewer.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    key: const ValueKey('bodyField'),
                    label: 'Notes',
                    controller: _body,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Please write your notes.';
                      if (s.length < 10) {
                        return 'Notes must be at least 10 characters.';
                      }
                      if (s.length > 5000) {
                        return 'Notes must be 5000 characters or fewer.';
                      }
                      return null;
                    },
                  ),
                  if (!_isEdit) ...[
                    const SizedBox(height: Spacing.lg),
                    SectionHeader(
                      title: 'Photos (${_photos.length}/$_maxPhotos)',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy || _photos.length >= _maxPhotos
                                ? null
                                : _pickFromGallery,
                            icon: const Icon(Icons.photo_library_rounded),
                            label: const Text('Gallery'),
                          ),
                        ),
                        const SizedBox(width: Spacing.md),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy || _photos.length >= _maxPhotos
                                ? null
                                : _pickFromCamera,
                            icon: const Icon(Icons.photo_camera_rounded),
                            label: const Text('Camera'),
                          ),
                        ),
                      ],
                    ),
                    if (_photos.isNotEmpty) ...[
                      const SizedBox(height: Spacing.md),
                      Wrap(
                        spacing: Spacing.md,
                        runSpacing: Spacing.md,
                        children: [
                          for (var i = 0; i < _photos.length; i++)
                            _Thumb(
                              path: _photos[i].path,
                              onRemove: busy
                                  ? null
                                  : () => setState(() => _photos.removeAt(i)),
                            ),
                        ],
                      ),
                    ],
                  ] else ...[
                    const SizedBox(height: Spacing.md),
                    Text(
                      'Photos can’t be changed after sharing.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: Spacing.xl),
                  if (busy && !_isEdit && editor.total > 0) ...[
                    LinearProgressIndicator(value: editor.progress),
                    const SizedBox(height: Spacing.sm),
                    Text(
                      editor.uploaded < editor.total
                          ? 'Uploading photo ${editor.uploaded + 1} of ${editor.total}…'
                          : 'Saving your note…',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: Spacing.lg),
                  ],
                  if (editor.error != null && !busy) ...[
                    Card(
                      color: theme.colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                                const SizedBox(width: Spacing.md),
                                Expanded(
                                  child: Text(
                                    editor.error!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Spacing.md),
                            OutlinedButton.icon(
                              onPressed: _submit,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.lg),
                  ],
                  PrimaryButton(
                    label: _isEdit ? 'Save changes' : 'Share note',
                    icon: _isEdit ? Icons.check_rounded : Icons.upload_rounded,
                    loading: busy,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path, required this.onRemove});

  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const size = 88.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Spacing.md),
              child: Image.file(File(path), fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: Spacing.xs,
            right: Spacing.xs,
            child: Material(
              color: scheme.surface,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.xs),
                  child: Icon(
                    Icons.close_rounded,
                    size: Spacing.lg,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
