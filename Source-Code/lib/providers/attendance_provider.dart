import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/attendance_model.dart';
import '../models/student_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AttendanceProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_attendance_records';

  List<AttendanceRecord> _records = [
    AttendanceRecord(
      id: 'att-1',
      studentId: 's-001',
      studentName: 'Aarav Nair',
      className: 'Grade 8',
      section: 'A',
      date: DateTime(2026, 12, 31),
      status: AttendanceStatus.present,
    ),
    AttendanceRecord(
      id: 'att-2',
      studentId: 's-002',
      studentName: 'Ananya Nair',
      className: 'Grade 5',
      section: 'B',
      date: DateTime(2026, 12, 31),
      status: AttendanceStatus.present,
    ),
    AttendanceRecord(
      id: 'att-3',
      studentId: 's-003',
      studentName: 'Rohan Verma',
      className: 'Grade 8',
      section: 'A',
      date: DateTime(2026, 12, 31),
      status: AttendanceStatus.late,
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _records = decoded.map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStorageKey, jsonEncode(_records.map((e) => e.toJson()).toList()));
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  AttendanceStatus? statusForStudentOnDate(String studentId, DateTime date) {
    return _records
        .where((r) => r.studentId == studentId && _sameDay(r.date, date))
        .firstOrNull
        ?.status;
  }

  Future<void> markAttendance({
    required UserModel actor,
    required StudentModel student,
    required DateTime date,
    required AttendanceStatus status,
  }) async {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can mark attendance.');
    }

    final idx = _records.indexWhere(
      (r) => r.studentId == student.id && _sameDay(r.date, date),
    );
    final record = AttendanceRecord(
      id: idx != -1 ? _records[idx].id : 'att-${DateTime.now().millisecondsSinceEpoch}-${student.id}',
      studentId: student.id,
      studentName: student.name,
      className: student.className,
      section: student.section,
      date: DateTime(date.year, date.month, date.day),
      status: status,
    );

    if (idx != -1) {
      _records[idx] = record;
    } else {
      _records.insert(0, record);
    }
    notifyListeners();
    await _persist();
  }

  /// Strictly filtered to the parent's linked [children].
  List<AttendanceRecord> recordsForChildren(List<StudentModel> children) {
    final childIds = children.map((c) => c.id).toSet();
    return List.unmodifiable(
      _records.where((r) => childIds.contains(r.studentId)),
    );
  }

  ({int present, int absent, int late, int total}) monthlySummary(
    String studentId,
    int year,
    int month,
  ) {
    final filtered = _records.where(
      (r) => r.studentId == studentId && r.date.year == year && r.date.month == month,
    );
    var p = 0, a = 0, l = 0;
    for (final r in filtered) {
      switch (r.status) {
        case AttendanceStatus.present:
          p++;
        case AttendanceStatus.absent:
          a++;
        case AttendanceStatus.late:
          l++;
      }
    }
    return (present: p, absent: a, late: l, total: p + a + l);
  }
}
