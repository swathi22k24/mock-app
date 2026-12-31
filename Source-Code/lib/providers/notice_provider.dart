import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/notice_model.dart';
import '../models/student_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class NoticeProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_notices_list';

  List<NoticeModel> _notices = [
    NoticeModel(
      id: 'n-1',
      title: 'Parent-Teacher Conference Schedule',
      body: 'Slots for Term 2 PTM are now open for booking.',
      category: NoticeCategory.event,
      targetClass: 'All Classes',
      publishedAt: DateTime(2026, 12, 31, 9, 0),
      authorName: 'Ms. Priya Sharma',
    ),
    NoticeModel(
      id: 'n-2',
      title: 'Mid-Term Mathematics Examination',
      body: 'Syllabus covers Chapters 1–4. Bring geometry box.',
      category: NoticeCategory.examination,
      targetClass: 'Grade 8 - A',
      publishedAt: DateTime(2026, 12, 30, 14, 30),
      authorName: 'Ms. Priya Sharma',
    ),
    NoticeModel(
      id: 'n-3',
      title: 'New Year Holiday',
      body: 'School will remain closed on 1st January 2027.',
      category: NoticeCategory.holiday,
      targetClass: 'All Classes',
      publishedAt: DateTime(2026, 12, 29, 11, 0),
      authorName: 'Administration',
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _notices = decoded.map((e) => NoticeModel.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStorageKey, jsonEncode(_notices.map((e) => e.toJson()).toList()));
  }

  List<NoticeModel> noticesForUser(UserModel user, List<StudentModel> linkedChildren) {
    if (user.role == UserRole.teacher) {
      return List.unmodifiable(_notices);
    }
    final childClasses = linkedChildren.map((c) => c.classAndSection).toSet();
    return List.unmodifiable(
      _notices.where(
        (n) => n.targetClass == 'All Classes' || childClasses.contains(n.targetClass),
      ),
    );
  }

  Future<void> publishNotice({
    required UserModel actor,
    required String title,
    required String body,
    required NoticeCategory category,
    required String targetClass,
  }) async {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can publish notices.');
    }
    _notices.insert(
      0,
      NoticeModel(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        body: body.trim(),
        category: category,
        targetClass: targetClass.trim(),
        publishedAt: DateTime.now(),
        authorName: actor.name,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> markAsRead({required String noticeId, required String userId}) async {
    final idx = _notices.indexWhere((n) => n.id == noticeId);
    if (idx == -1) return;
    if (_notices[idx].isReadBy(userId)) return;
    _notices[idx] = _notices[idx].copyWith(
      readByUserIds: [..._notices[idx].readByUserIds, userId],
    );
    notifyListeners();
    await _persist();
  }
}
