import '../models/note.dart';
import '../models/ranked_note.dart';
import '../models/rating.dart';
import '../models/report.dart';

const double defaultGlobalAverage = 3.5;
const int priorWeight = 5;

/// C: average of all ratings, or 3.5 when there are none.
double globalAverage(List<Rating> ratings) {
  if (ratings.isEmpty) return defaultGlobalAverage;
  return ratings.fold<int>(0, (s, r) => s + r.stars) / ratings.length;
}

/// score = (v/(v+5))*avg + (5/(v+5))*C
double bayesianScore({
  required double avg,
  required int v,
  required double c,
}) => (v / (v + priorWeight)) * avg + (priorWeight / (v + priorWeight)) * c;

/// Computes avg, count, score and report count for every note.
List<RankedNote> rankNotes(
  List<Note> notes,
  List<Rating> ratings,
  List<Report> reports,
) {
  // Ratings of deleted notes must not influence C.
  final ids = {for (final n in notes) n.id};
  final c = globalAverage(
    ratings.where((r) => ids.contains(r.noteId)).toList(),
  );
  final sums = <String, int>{};
  final counts = <String, int>{};
  for (final r in ratings) {
    sums[r.noteId] = (sums[r.noteId] ?? 0) + r.stars;
    counts[r.noteId] = (counts[r.noteId] ?? 0) + 1;
  }
  final reportCounts = <String, int>{};
  for (final r in reports) {
    reportCounts[r.noteId] = (reportCounts[r.noteId] ?? 0) + 1;
  }
  return [
    for (final n in notes)
      () {
        final v = counts[n.id] ?? 0;
        final avg = v == 0 ? 0.0 : sums[n.id]! / v;
        return RankedNote(
          note: n,
          average: avg,
          count: v,
          score: bayesianScore(avg: avg, v: v, c: c),
          reportCount: reportCounts[n.id] ?? 0,
        );
      }(),
  ];
}

/// Case-insensitive match on title or body. An empty query matches all.
bool noteMatches(Note note, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return note.title.toLowerCase().contains(q) ||
      note.body.toLowerCase().contains(q);
}

/// Best first: rated notes by score, then unrated notes (newest first).
/// An unrated note never comes before a rated one, even though its score
/// equals the global average C.
List<RankedNote> sortBestFirst(Iterable<RankedNote> notes) {
  final list = notes.toList();
  list.sort((a, b) {
    final aRated = a.count > 0;
    final bRated = b.count > 0;
    if (aRated != bRated) return aRated ? -1 : 1;
    if (aRated) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
    }
    return b.note.createdAt.compareTo(a.note.createdAt);
  });
  return list;
}
