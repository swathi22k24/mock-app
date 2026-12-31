import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

class NotificationProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_notifications';
  static const _kPrefsKey = 'cc_notification_prefs';

  final Map<NotificationType, bool> _preferences = {
    for (final t in NotificationType.values) t: true,
  };

  List<AppNotificationModel> _items = [
    AppNotificationModel(
      id: 'notif-1',
      type: NotificationType.homework,
      title: 'New Homework Assigned',
      body: 'Algebra: Linear Equations Worksheet • Due Tomorrow',
      targetUserId: 'p-201',
      targetRole: UserRole.parent,
      timestamp: DateTime(2026, 12, 31, 10, 0),
    ),
    AppNotificationModel(
      id: 'notif-2',
      type: NotificationType.notice,
      title: 'Parent-Teacher Conference Schedule',
      body: 'Slots for Term 2 PTM are now open for booking.',
      targetUserId: 'p-201',
      targetRole: UserRole.parent,
      timestamp: DateTime(2026, 12, 31, 9, 0),
    ),
    AppNotificationModel(
      id: 'notif-3',
      type: NotificationType.message,
      title: 'New Parent Message',
      body: 'Mr. Arjun Nair: Could you share the extra practice sheet?',
      targetUserId: 't-101',
      targetRole: UserRole.teacher,
      timestamp: DateTime(2026, 12, 31, 10, 15),
    ),
    AppNotificationModel(
      id: 'notif-4',
      type: NotificationType.meeting,
      title: 'Meeting Request',
      body: 'Mr. Arjun Nair requested a meeting on Thu, 4:00 PM.',
      targetUserId: 't-101',
      targetRole: UserRole.teacher,
      timestamp: DateTime(2026, 12, 31, 11, 0),
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _items = decoded
          .map((e) => AppNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    final rawPrefs = prefs.getString(_kPrefsKey);
    if (rawPrefs != null) {
      final map = jsonDecode(rawPrefs) as Map<String, dynamic>;
      for (final t in NotificationType.values) {
        if (map[t.name] is bool) _preferences[t] = map[t.name] as bool;
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
  }

  bool isEnabled(NotificationType type) => _preferences[type] ?? true;

  Future<void> setPreference(NotificationType type, bool enabled) async {
    _preferences[type] = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kPrefsKey,
      jsonEncode({for (final e in _preferences.entries) e.key.name: e.value}),
    );
  }

  /// Ensures notifications reach only the intended user and role.
  List<AppNotificationModel> notificationsForUser(UserModel user) {
    return List.unmodifiable(
      _items.where(
        (n) =>
            n.targetUserId == user.id &&
            n.targetRole == user.role &&
            isEnabled(n.type),
      ),
    );
  }

  int unreadCountForUser(UserModel user) =>
      notificationsForUser(user).where((n) => !n.isRead).length;

  Future<void> markAsRead(String id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx == -1 || _items[idx].isRead) return;
    _items[idx] = _items[idx].copyWith(isRead: true);
    notifyListeners();
    await _persist();
  }

  Future<void> markAllAsRead(UserModel user) async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].targetUserId == user.id && !_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
    await _persist();
  }
}
