import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/contributor.dart';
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

  static List<RankedNote> _bestFirst(Iterable<RankedNote> notes) {
    final list = notes.toList();
    list.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0
          ? byScore
          : b.note.createdAt.compareTo(a.note.createdAt);
    });
    return list;
  }

  /// Non-hidden notes of a course, best score first, optionally for one week.
  List<RankedNote> notesForCourse(String courseId, {int? week}) {
    return _bestFirst(
      _ranked.where(
        (r) =>
            !r.hidden &&
            r.note.courseId == courseId &&
            (week == null || r.note.week == week),
      ),
    );
  }

  /// All non-hidden notes across all courses, best score first.
  List<RankedNote> get topNotes => _bestFirst(_ranked.where((r) => !r.hidden));

  /// Non-hidden notes matching [query] (title or body), best score first.
  List<RankedNote> searchNotes(String query) =>
      topNotes.where((r) => noteMatches(r.note, query)).toList();

  /// Top notes matching [query], each with its real position in the ranking.
  List<({int rank, RankedNote ranked})> topNotesMatching(String query) {
    final all = topNotes;
    return [
      for (var i = 0; i < all.length; i++)
        if (noteMatches(all[i].note, query)) (rank: i + 1, ranked: all[i]),
    ];
  }

  /// 10 points per visible note shared (notes hidden by reports earn
  /// nothing). Computed, never saved.
  static const int pointsPerNote = 10;

  int pointsFor(String userId) =>
      _ranked.where((r) => !r.hidden && r.note.authorId == userId).length *
      pointsPerNote;

  /// Users with the most points, computed from the notes stream.
  List<Contributor> topContributors({int limit = 10}) {
    final counts = <String, int>{};
    final names = <String, String>{};
    final newest = <String, DateTime>{};
    for (final n in _ranked.where((r) => !r.hidden).map((r) => r.note)) {
      counts[n.authorId] = (counts[n.authorId] ?? 0) + 1;
      final seen = newest[n.authorId];
      if (seen == null || n.createdAt.isAfter(seen)) {
        newest[n.authorId] = n.createdAt;
        names[n.authorId] = n.authorName; // latest name wins
      }
    }
    final list =
        [
          for (final e in counts.entries)
            Contributor(
              userId: e.key,
              name: names[e.key] ?? 'Student',
              points: e.value * pointsPerNote,
            ),
        ]..sort((a, b) {
          final byPoints = b.points.compareTo(a.points);
          return byPoints != 0
              ? byPoints
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    return list.take(limit).toList();
  }

  /// Every note by [authorId], hidden or not, newest first.
  List<RankedNote> notesByAuthor(String authorId) {
    final list = _ranked.where((r) => r.note.authorId == authorId).toList();
    list.sort((a, b) => b.note.createdAt.compareTo(a.note.createdAt));
    return list;
  }

  bool hasReported(String noteId, String userId) =>
      _reports.any((r) => r.noteId == noteId && r.userId == userId);

  /// Reports a note as wrong. Returns null on success, otherwise a message.
  /// Nothing is written if the user already reported it or wrote it.
  Future<String?> report({
    required String noteId,
    required String authorId,
    required String userId,
    required String reason,
  }) async {
    if (userId == authorId) return "You can't report your own note.";
    if (hasReported(noteId, userId)) return 'You already reported this note.';
    try {
      await _repo.setReport(
        noteId: noteId,
        userId: userId,
        reason: reason.trim(),
      );
      return null;
    } on DataFailure catch (e) {
      return e.message;
    }
  }

  /// The stars [userId] gave [noteId], or null if they have not rated it.
  int? ratingBy(String noteId, String userId) {
    for (final r in _ratings) {
      if (r.noteId == noteId && r.userId == userId) return r.stars;
    }
    return null;
  }

  /// Saves (or changes) the user's rating. Returns null on success,
  /// otherwise a friendly error message.
  Future<String?> rate({
    required String noteId,
    required String authorId,
    required String userId,
    required int stars,
  }) async {
    if (userId == authorId) return "You can't rate your own note.";
    if (stars < 1 || stars > 5) return 'Choose between 1 and 5 stars.';
    try {
      await _repo.setRating(noteId: noteId, userId: userId, stars: stars);
      return null;
    } on DataFailure catch (e) {
      return e.message;
    }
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
