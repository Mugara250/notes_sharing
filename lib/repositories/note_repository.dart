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
}
