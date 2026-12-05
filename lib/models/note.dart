class Note {
  const Note({
    required this.id,
    required this.courseId,
    required this.authorId,
    required this.authorName,
    required this.week,
    required this.title,
    required this.body,
    required this.imageUrls,
    required this.createdAt,
  });

  final String id;
  final String courseId;
  final String authorId;
  final String authorName;
  final int week;
  final String title;
  final String body;
  final List<String> imageUrls;
  final DateTime createdAt;

  String? get firstImageUrl => imageUrls.isEmpty ? null : imageUrls.first;

  /// [d]['createdAt'] must already be a [DateTime] (or null while pending);
  /// the repository converts Firestore timestamps.
  factory Note.fromMap(String id, Map<String, dynamic> d) => Note(
    id: id,
    courseId: (d['courseId'] as String?) ?? '',
    authorId: (d['authorId'] as String?) ?? '',
    authorName: (d['authorName'] as String?) ?? 'Unknown',
    week: (d['week'] as num?)?.toInt() ?? 1,
    title: (d['title'] as String?) ?? '',
    body: (d['body'] as String?) ?? '',
    imageUrls: List<String>.from(d['imageUrls'] as List? ?? const []),
    createdAt: (d['createdAt'] as DateTime?) ?? DateTime.now(),
  );
}
