import 'package:cloud_firestore/cloud_firestore.dart';

/// Thrown by repositories with a message that is safe to show to the user.
class DataFailure implements Exception {
  const DataFailure(this.message);
  final String message;
  @override
  String toString() => message;

  factory DataFailure.from(Object e) {
    if (e is DataFailure) return e;
    if (e is FirebaseException) {
      switch (e.code) {
        case 'unavailable':
        case 'network-request-failed':
          return const DataFailure(
            'No internet connection. Check your network and try again.',
          );
        case 'permission-denied':
          return const DataFailure('You do not have permission to do that.');
      }
    }
    return const DataFailure('Something went wrong. Please try again.');
  }
}
