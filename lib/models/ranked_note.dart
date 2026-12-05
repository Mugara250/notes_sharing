import 'note.dart';

/// A note plus values computed in the app. Never saved to Firestore.
class RankedNote {
  const RankedNote({
    required this.note,
    required this.average,
    required this.count,
    required this.score,
    required this.reportCount,
  });

  final Note note;
  final double average;
  final int count;
  final double score;
  final int reportCount;

  bool get hidden => reportCount >= 3;
}
