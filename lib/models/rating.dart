class Rating {
  const Rating({
    required this.noteId,
    required this.userId,
    required this.stars,
  });

  final String noteId;
  final String userId;
  final int stars;

  factory Rating.fromMap(Map<String, dynamic> d) => Rating(
    noteId: (d['noteId'] as String?) ?? '',
    userId: (d['userId'] as String?) ?? '',
    stars: (d['stars'] as num?)?.toInt() ?? 0,
  );
}
