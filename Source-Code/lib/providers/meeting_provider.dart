import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/meeting_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class MeetingProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_meeting_requests';

  List<MeetingRequestModel> _requests = [
    MeetingRequestModel(
      id: 'mr-1',
      parentId: 'p-201',
      parentName: 'Mr. Arjun Nair',
      teacherId: 't-101',
      teacherName: 'Ms. Priya Sharma',
      studentName: 'Aarav Nair',
      preferredDate: DateTime(2027, 1, 2),
      preferredTime: '4:00 PM',
      reason: 'Mid-term math progress',
      optionalMessage: 'Would like to discuss algebra practice.',
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _requests = decoded
        .map((e) => MeetingRequestModel.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      jsonEncode(_requests.map((e) => e.toJson()).toList()),
    );
  }

  List<MeetingRequestModel> requestsForUser(UserModel user) {
    return List.unmodifiable(
      _requests.where(
        (r) => user.role == UserRole.teacher
            ? r.teacherId == user.id
            : r.parentId == user.id,
      ),
    );
  }

  Future<void> createRequest({
    required UserModel parent,
    required String studentName,
    required DateTime preferredDate,
    required String preferredTime,
    required String reason,
    String optionalMessage = '',
  }) async {
    if (parent.role != UserRole.parent) {
      throw const UnauthorizedRoleException('Only parents can request meetings.');
    }
    _requests.insert(
      0,
      MeetingRequestModel(
        id: 'mr-${DateTime.now().millisecondsSinceEpoch}',
        parentId: parent.id,
        parentName: parent.name,
        teacherId: 't-101',
        teacherName: 'Ms. Priya Sharma',
        studentName: studentName,
        preferredDate: preferredDate,
        preferredTime: preferredTime.trim(),
        reason: reason.trim(),
        optionalMessage: optionalMessage.trim(),
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> respondToRequest({
    required UserModel teacher,
    required String requestId,
    required MeetingStatus status,
    String? suggestedTiming,
  }) async {
    if (teacher.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can respond to meeting requests.');
    }
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    _requests[idx] = _requests[idx].copyWith(
      status: status,
      suggestedTiming: suggestedTiming,
    );
    notifyListeners();
    await _persist();
  }
}
