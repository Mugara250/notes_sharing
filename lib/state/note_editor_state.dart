import 'package:flutter/foundation.dart';

import '../repositories/data_failure.dart';
import '../repositories/note_repository.dart';
import '../repositories/photo_repository.dart';

/// Share / edit / delete a note, including photo upload progress.
/// Photos that already uploaded are remembered, so Retry after a failure
/// only uploads the ones that are still missing.
class NoteEditorState extends ChangeNotifier {
  NoteEditorState(this._notes, this._photos);

  final NoteRepository _notes;
  final PhotoRepository _photos;

  final Map<String, String> _uploadedUrls = {}; // local path -> secure_url
  bool _busy = false;
  String? _error;
  int _uploaded = 0;
  int _total = 0;

  bool get busy => _busy;
  String? get error => _error;
  int get uploaded => _uploaded;
  int get total => _total;
  double? get progress => _total == 0 ? null : _uploaded / _total;

  /// Call when opening the form. Does not notify (safe from initState).
  void reset() {
    _busy = false;
    _error = null;
    _uploaded = 0;
    _total = 0;
    _uploadedUrls.clear();
  }

  Future<bool> share({
    required String courseId,
    required String authorId,
    required String authorName,
    required int week,
    required String title,
    required String body,
    required List<String> photoPaths,
  }) {
    return _run(() async {
      _total = photoPaths.length;
      _uploaded = photoPaths.where(_uploadedUrls.containsKey).length;
      notifyListeners();
      for (final path in photoPaths) {
        if (_uploadedUrls.containsKey(path)) continue;
        _uploadedUrls[path] = await _photos.upload(path);
        _uploaded++;
        notifyListeners();
      }
      await _notes.addNote(
        courseId: courseId,
        authorId: authorId,
        authorName: authorName,
        week: week,
        title: title.trim(),
        body: body.trim(),
        imageUrls: [for (final p in photoPaths) _uploadedUrls[p]!],
      );
      _uploadedUrls.clear();
    });
  }

  Future<bool> update(
    String noteId, {
    required int week,
    required String title,
    required String body,
  }) {
    return _run(
      () => _notes.updateNote(
        noteId,
        week: week,
        title: title.trim(),
        body: body.trim(),
      ),
    );
  }

  /// Returns null on success, otherwise a friendly error message.
  Future<String?> delete(String noteId) async {
    final ok = await _run(() => _notes.deleteNote(noteId));
    return ok ? null : _error;
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on DataFailure catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
