import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/remark_model.dart';
import '../models/student_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class RemarkProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_progress_remarks';

  List<ProgressRemarkModel> _remarks = [
    ProgressRemarkModel(
      id: 'rem-1',
      studentId: 's-001',
      studentName: 'Aarav Nair',
      teacherName: 'Ms. Priya Sharma',
      subject: 'Mathematics',
      category: RemarkCategory.academic,
      note: 'Shows strong problem-solving skills and participates actively in class.',
      createdAt: DateTime(2026, 12, 30),
    ),
    ProgressRemarkModel(
      id: 'rem-2',
      studentId: 's-002',
      studentName: 'Ananya Nair',
      teacherName: 'Ms. Priya Sharma',
      subject: 'Science',
      category: RemarkCategory.achievement,
      note: 'Won 1st place in the Grade 5 Science Quiz.',
      createdAt: DateTime(2026, 12, 29),
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _remarks = decoded
        .map((e) => ProgressRemarkModel.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStorageKey, jsonEncode(_remarks.map((e) => e.toJson()).toList()));
  }

  List<ProgressRemarkModel> remarksForUser(
    UserModel user,
    List<StudentModel> linkedChildren,
  ) {
    if (user.role == UserRole.teacher) {
      return List.unmodifiable(_remarks);
    }
    final childIds = linkedChildren.map((c) => c.id).toSet();
    return List.unmodifiable(
      _remarks.where((r) => childIds.contains(r.studentId)),
    );
  }

  Future<void> addRemark({
    required UserModel actor,
    required StudentModel student,
    required String subject,
    required RemarkCategory category,
    required String note,
  }) async {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can add progress remarks.');
    }
    _remarks.insert(
      0,
      ProgressRemarkModel(
        id: 'rem-${DateTime.now().millisecondsSinceEpoch}',
        studentId: student.id,
        studentName: student.name,
        teacherName: actor.name,
        subject: subject.trim(),
        category: category,
        note: note.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> addParentReply({
    required String remarkId,
    required String reply,
  }) async {
    final trimmed = reply.trim();
    if (trimmed.isEmpty) return;
    final idx = _remarks.indexWhere((r) => r.id == remarkId);
    if (idx == -1) return;
    _remarks[idx] = _remarks[idx].copyWith(parentReply: trimmed);
    notifyListeners();
    await _persist();
  }
}
