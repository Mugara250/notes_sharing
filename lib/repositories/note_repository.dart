import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note.dart';
import '../models/rating.dart';
import '../models/report.dart';
import 'data_failure.dart';

class NoteRepository {
  NoteRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Note>> watchNotes() {
    return _db
        .collection('notes')
        .snapshots()
        .map(
          (s) => s.docs.map((d) {
            final data = d.data();
            data['createdAt'] = (data['createdAt'] as Timestamp?)?.toDate();
            return Note.fromMap(d.id, data);
          }).toList(),
        )
        .handleError((Object e) => throw DataFailure.from(e));
  }

  Stream<List<Rating>> watchRatings() {
    return _db
        .collection('ratings')
        .snapshots()
        .map((s) => s.docs.map((d) => Rating.fromMap(d.data())).toList())
        .handleError((Object e) => throw DataFailure.from(e));
  }

  Stream<List<Report>> watchReports() {
    return _db
        .collection('reports')
        .snapshots()
        .map((s) => s.docs.map((d) => Report.fromMap(d.data())).toList())
        .handleError((Object e) => throw DataFailure.from(e));
  }

  Future<void> addNote({
    required String courseId,
    required String authorId,
    required String authorName,
    required int week,
    required String title,
    required String body,
    required List<String> imageUrls,
  }) async {
    try {
      await _db.collection('notes').add({
        'courseId': courseId,
        'authorId': authorId,
        'authorName': authorName,
        'week': week,
        'title': title,
        'body': body,
        'imageUrls': imageUrls,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw DataFailure.from(e);
    }
  }

  Future<void> updateNote(
    String id, {
    required int week,
    required String title,
    required String body,
  }) async {
    try {
      await _db.collection('notes').doc(id).update({
        'week': week,
        'title': title,
        'body': body,
      });
    } catch (e) {
      throw DataFailure.from(e);
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _db.collection('notes').doc(id).delete();
    } catch (e) {
      throw DataFailure.from(e);
    }
  }

  /// One rating per person: the document id is noteId_uid, so a second call
  /// by the same user replaces (updates) their earlier rating.
  Future<void> setRating({
    required String noteId,
    required String userId,
    required int stars,
  }) async {
    try {
      await _db.collection('ratings').doc('${noteId}_$userId').set({
        'noteId': noteId,
        'userId': userId,
        'stars': stars,
      });
    } catch (e) {
      throw DataFailure.from(e);
    }
  }

  /// Report id is noteId_uid, so each person can report a note only once.
  Future<void> setReport({
    required String noteId,
    required String userId,
    required String reason,
  }) async {
    try {
      await _db.collection('reports').doc('${noteId}_$userId').set({
        'noteId': noteId,
        'userId': userId,
        'reason': reason,
      });
    } catch (e) {
      throw DataFailure.from(e);
    }
  }
}
