import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/course.dart';
import 'data_failure.dart';

class CourseRepository {
  CourseRepository({FirebaseFirestore? firestore})
    : _col = (firestore ?? FirebaseFirestore.instance).collection('courses');

  final CollectionReference<Map<String, dynamic>> _col;

  Stream<List<Course>> watchCourses() {
    return _col
        .snapshots()
        .map((s) => s.docs.map((d) => Course.fromMap(d.id, d.data())).toList())
        .handleError((Object e) => throw DataFailure.from(e));
  }

  Future<void> addCourse({required String code, required String name}) async {
    try {
      await _col.add(Course(id: '', code: code, name: name).toMap());
    } catch (e) {
      throw DataFailure.from(e);
    }
  }
}
