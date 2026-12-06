import 'package:flutter_test/flutter_test.dart';
import 'package:notes_sharing/models/note.dart';
import 'package:notes_sharing/models/rating.dart';
import 'package:notes_sharing/models/report.dart';
import 'package:notes_sharing/state/ranking.dart';

Note note(String id) => Note(
  id: id,
  courseId: 'c',
  authorId: 'a',
  authorName: 'A',
  week: 1,
  title: id,
  body: '',
  imageUrls: const [],
  createdAt: DateTime(2026),
);

void main() {
  test('global average defaults to 3.5 with no ratings', () {
    expect(globalAverage(const []), 3.5);
  });

  test('score shrinks toward C; unrated note scores C', () {
    final ratings = [
      for (var i = 0; i < 5; i++) Rating(noteId: 'a', userId: 'u$i', stars: 5),
      const Rating(noteId: 'b', userId: 'u1', stars: 5),
    ];
    final ranked = rankNotes([note('a'), note('b'), note('c')], ratings, []);
    final c = globalAverage(ratings); // 36/6 = 6/... = 5.0
    expect(c, 5.0);
    final a = ranked[0], b = ranked[1], none = ranked[2];
    expect(a.count, 5);
    expect(a.average, 5);
    expect(none.score, c);
    expect(none.count, 0);
    expect(a.score, greaterThanOrEqualTo(b.score));
  });

  test('hidden at 3 reports', () {
    Report r(String u) => Report(noteId: 'a', userId: u, reason: 'x');
    expect(rankNotes([note('a')], [], [r('1'), r('2')]).first.hidden, false);
    expect(
      rankNotes([note('a')], [], [r('1'), r('2'), r('3')]).first.hidden,
      true,
    );
  });

  test('unrated notes always come after rated ones', () {
    // Low-rated note (avg 1) vs unrated note (score = C = 1 here too, but
    // with a higher global C the unrated one would outscore it).
    final ratings = [
      const Rating(noteId: 'low', userId: 'u1', stars: 1),
      const Rating(noteId: 'high', userId: 'u1', stars: 5),
      const Rating(noteId: 'high', userId: 'u2', stars: 5),
      const Rating(noteId: 'high', userId: 'u3', stars: 5),
    ];
    final ranked = rankNotes(
      [note('new'), note('low'), note('high')],
      ratings,
      [],
    );
    final unrated = ranked.firstWhere((r) => r.note.id == 'new');
    final low = ranked.firstWhere((r) => r.note.id == 'low');
    expect(unrated.score, greaterThan(low.score)); // the bug scenario
    final order = sortBestFirst(ranked).map((r) => r.note.id).toList();
    expect(order, ['high', 'low', 'new']);
  });
}
