class Course {
  const Course({required this.id, required this.code, required this.name});

  final String id;
  final String code;
  final String name;

  factory Course.fromMap(String id, Map<String, dynamic> d) => Course(
    id: id,
    code: (d['code'] as String?) ?? '',
    name: (d['name'] as String?) ?? '',
  );

  Map<String, dynamic> toMap() => {'code': code, 'name': name};
}
