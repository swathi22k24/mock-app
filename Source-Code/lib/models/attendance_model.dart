enum AttendanceStatus {
  present('Present'),
  absent('Absent'),
  late('Late');

  const AttendanceStatus(this.label);
  final String label;
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.section,
    required this.date,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String section;
  final DateTime date;
  final AttendanceStatus status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'className': className,
        'section': section,
        'date': date.toIso8601String(),
        'status': status.name,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) => AttendanceRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        className: json['className'] as String,
        section: json['section'] as String,
        date: DateTime.parse(json['date'] as String),
        status: AttendanceStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => AttendanceStatus.present,
        ),
      );
}
