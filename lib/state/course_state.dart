import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';
import '../repositories/data_failure.dart';

class CourseState extends ChangeNotifier {
  CourseState(this._repo) {
    _listen();
  }

  final CourseRepository _repo;
  StreamSubscription<List<Course>>? _sub;
  List<Course> _courses = const [];
  bool _loading = true;
  String? _error;

  List<Course> get courses => _courses;
  bool get loading => _loading;
  String? get error => _error;

  Course? byId(String id) {
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  void _listen() {
    _sub?.cancel();
    _loading = true;
    _error = null;
    _sub = _repo.watchCourses().listen(
      (list) {
        _courses = [
          ...list,
        ]..sort((a, b) => a.code.toLowerCase().compareTo(b.code.toLowerCase()));
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = DataFailure.from(e).message;
        _loading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    _listen();
    notifyListeners();
  }

  /// Returns null on success, otherwise a friendly error message.
  Future<String?> addCourse(String code, String name) async {
    try {
      await _repo.addCourse(code: code.trim().toUpperCase(), name: name.trim());
      return null;
    } on DataFailure catch (e) {
      return e.message;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
