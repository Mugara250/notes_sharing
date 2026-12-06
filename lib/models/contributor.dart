/// A user's leaderboard entry. Points are computed, never saved.
class Contributor {
  const Contributor({
    required this.userId,
    required this.name,
    required this.points,
  });

  final String userId;
  final String name;
  final int points;
}
