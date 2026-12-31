import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/homework_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class HomeworkProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_homework_list';

  List<HomeworkModel> _items = [
    HomeworkModel(
      id: 'hw-1',
      subject: 'Mathematics',
      title: 'Algebra: Linear Equations Worksheet',
      description: 'Complete exercises 1 to 15 from Chapter 4.',
      className: 'Grade 8 - A',
      assignedDate: DateTime(2026, 12, 30),
      dueDate: DateTime(2027, 1, 2),
      attachments: const ['chapter4_worksheet.pdf'],
      isPublished: true,
    ),
    HomeworkModel(
      id: 'hw-2',
      subject: 'Mathematics',
      title: 'Fractions & Decimals Practice',
      description: 'Solve word problems on page 32.',
      className: 'Grade 5 - B',
      assignedDate: DateTime(2026, 12, 31),
      dueDate: DateTime(2027, 1, 3),
      isPublished: true,
    ),
  ];

  List<HomeworkModel> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;

    final decoded = jsonDecode(raw) as List<dynamic>;
    _items = decoded
        .map((e) => HomeworkModel.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
  }

  void _requireTeacher(UserModel actor) {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can manage homework.');
    }
  }

  Future<void> createHomework({
    required UserModel actor,
    required HomeworkModel homework,
  }) async {
    _requireTeacher(actor);
    _items.insert(0, homework);
    notifyListeners();
    await _persist();
  }

  Future<void> updateHomework({
    required UserModel actor,
    required HomeworkModel updated,
  }) async {
    _requireTeacher(actor);
    final idx = _items.indexWhere((h) => h.id == updated.id);
    if (idx != -1) {
      _items[idx] = updated;
      notifyListeners();
      await _persist();
    }
  }

  Future<void> togglePublish({
    required UserModel actor,
    required String id,
  }) async {
    _requireTeacher(actor);
    final idx = _items.indexWhere((h) => h.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isPublished: !_items[idx].isPublished);
      notifyListeners();
      await _persist();
    }
  }

  Future<void> deleteHomework({
    required UserModel actor,
    required String id,
  }) async {
    _requireTeacher(actor);
    _items.removeWhere((h) => h.id == id);
    notifyListeners();
    await _persist();
  }
}
