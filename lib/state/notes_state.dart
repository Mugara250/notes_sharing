import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../models/ranked_note.dart';
import '../models/rating.dart';
import '../models/report.dart';
import '../repositories/data_failure.dart';
import '../repositories/note_repository.dart';
import 'ranking.dart';

/// Listens to notes, ratings and reports and computes avg, count, score
/// and hidden for every note.
class NotesState extends ChangeNotifier {
  NotesState(this._repo) {
    _listen();
  }

  final NoteRepository _repo;
  final List<StreamSubscription<Object>> _subs = [];

  List<Note> _notes = const [];
  List<Rating> _ratings = const [];
  List<Report> _reports = const [];
  bool _notesLoaded = false;
  bool _ratingsLoaded = false;
  bool _reportsLoaded = false;
  String? _error;
  List<RankedNote> _ranked = const [];

  bool get loading =>
      _error == null && !(_notesLoaded && _ratingsLoaded && _reportsLoaded);
  String? get error => _error;

  /// Non-hidden notes of a course, best score first, optionally for one week.
  List<RankedNote> notesForCourse(String courseId, {int? week}) {
    final list = _ranked
        .where(
          (r) =>
              !r.hidden &&
              r.note.courseId == courseId &&
              (week == null || r.note.week == week),
        )
        .toList();
    list.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0
          ? byScore
          : b.note.createdAt.compareTo(a.note.createdAt);
    });
    return list;
  }

  /// A note by id (hidden or not), or null if it does not exist (any more).
  RankedNote? rankedNote(String id) {
    for (final r in _ranked) {
      if (r.note.id == id) return r;
    }
    return null;
  }

  void _listen() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _error = null;
    _notesLoaded = _ratingsLoaded = _reportsLoaded = false;

    void onError(Object e) {
      _error = DataFailure.from(e).message;
      notifyListeners();
    }

    _subs.add(
      _repo.watchNotes().listen((v) {
        _notes = v;
        _notesLoaded = true;
        _update();
      }, onError: onError),
    );
    _subs.add(
      _repo.watchRatings().listen((v) {
        _ratings = v;
        _ratingsLoaded = true;
        _update();
      }, onError: onError),
    );
    _subs.add(
      _repo.watchReports().listen((v) {
        _reports = v;
        _reportsLoaded = true;
        _update();
      }, onError: onError),
    );
  }

  void _update() {
    _ranked = rankNotes(_notes, _ratings, _reports);
    notifyListeners();
  }

  void retry() {
    _listen();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
