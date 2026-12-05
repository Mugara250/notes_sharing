/// Profile data stored in users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
  });

  final String uid;
  final String displayName;
  final String email;

  Map<String, dynamic> toMap() => {'displayName': displayName, 'email': email};
}
