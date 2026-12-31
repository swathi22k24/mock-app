class StudentModel {
  const StudentModel({
    required this.id,
    required this.name,
    required this.admissionNumber,
    required this.className,
    required this.section,
    required this.parentId,
    required this.parentName,
    required this.parentEmail,
  });

  final String id;
  final String name;
  final String admissionNumber;
  final String className;
  final String section;
  final String parentId;
  final String parentName;
  final String parentEmail;

  String get classAndSection => '$className - $section';

  StudentModel copyWith({
    String? name,
    String? admissionNumber,
    String? className,
    String? section,
    String? parentId,
    String? parentName,
    String? parentEmail,
  }) {
    return StudentModel(
      id: id,
      name: name ?? this.name,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      className: className ?? this.className,
      section: section ?? this.section,
      parentId: parentId ?? this.parentId,
      parentName: parentName ?? this.parentName,
      parentEmail: parentEmail ?? this.parentEmail,
    );
  }
}
