class Report {
  const Report({
    required this.noteId,
    required this.userId,
    required this.reason,
  });

  final String noteId;
  final String userId;
  final String reason;

  factory Report.fromMap(Map<String, dynamic> d) => Report(
    noteId: (d['noteId'] as String?) ?? '',
    userId: (d['userId'] as String?) ?? '',
    reason: (d['reason'] as String?) ?? '',
  );
}
