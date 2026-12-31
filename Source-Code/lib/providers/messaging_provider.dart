import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class MessagingProvider extends ChangeNotifier {
  static const _kStorageKey = 'cc_conversations';

  List<ConversationModel> _conversations = [
    ConversationModel(
      id: 'conv-1',
      teacherId: 't-101',
      teacherName: 'Ms. Priya Sharma',
      parentId: 'p-201',
      parentName: 'Mr. Arjun Nair',
      studentName: 'Aarav Nair',
      unreadForTeacher: 1,
      messages: [
        ChatMessage(
          id: 'msg-1',
          senderId: 't-101',
          senderName: 'Ms. Priya Sharma',
          text: 'Extra practice sheet has been uploaded to Homework.',
          timestamp: DateTime(2026, 12, 31, 9, 45),
        ),
        ChatMessage(
          id: 'msg-2',
          senderId: 'p-201',
          senderName: 'Mr. Arjun Nair',
          text: 'Could you share the extra practice sheet for chapter 4?',
          timestamp: DateTime(2026, 12, 31, 10, 15),
        ),
      ],
    ),
    ConversationModel(
      id: 'conv-2',
      teacherId: 't-101',
      teacherName: 'Ms. Priya Sharma',
      parentId: 'p-202',
      parentName: 'Mrs. Meera Verma',
      studentName: 'Rohan Verma',
      messages: [
        ChatMessage(
          id: 'msg-3',
          senderId: 'p-202',
          senderName: 'Mrs. Meera Verma',
          text: 'Thank you for the update on Rohan\'s math quiz!',
          timestamp: DateTime(2026, 12, 30, 16, 20),
        ),
      ],
    ),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw == null) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    _conversations = decoded
        .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kStorageKey,
      jsonEncode(_conversations.map((e) => e.toJson()).toList()),
    );
  }

  /// Returns only conversations belonging to [user].
  List<ConversationModel> conversationsForUser(UserModel user) {
    return List.unmodifiable(
      _conversations.where(
        (c) => user.role == UserRole.teacher
            ? c.teacherId == user.id
            : c.parentId == user.id,
      ),
    );
  }

  /// Enforces family/participant-level access control.
  ConversationModel getConversationOrThrow(String conversationId, UserModel user) {
    final conv = _conversations.where((c) => c.id == conversationId).firstOrNull;
    if (conv == null) {
      throw const UnauthorizedRoleException('Conversation not found.');
    }
    if (conv.teacherId != user.id && conv.parentId != user.id) {
      throw const UnauthorizedRoleException(
        'Access denied: you cannot view conversations belonging to other families.',
      );
    }
    return conv;
  }

  Future<void> markRead({
    required String conversationId,
    required UserModel user,
  }) async {
    final conv = getConversationOrThrow(conversationId, user);
    final idx = _conversations.indexWhere((c) => c.id == conv.id);
    if (idx == -1) return;
    _conversations[idx] = user.role == UserRole.teacher
        ? conv.copyWith(unreadForTeacher: 0)
        : conv.copyWith(unreadForParent: 0);
    notifyListeners();
    await _persist();
  }

  Future<void> sendMessage({
    required String conversationId,
    required UserModel sender,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final conv = getConversationOrThrow(conversationId, sender);
    final idx = _conversations.indexWhere((c) => c.id == conv.id);
    if (idx == -1) return;

    final msg = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      senderId: sender.id,
      senderName: sender.name,
      text: trimmed,
      timestamp: DateTime.now(),
    );

    _conversations[idx] = conv.copyWith(
      messages: [...conv.messages, msg],
      unreadForTeacher:
          sender.role == UserRole.parent ? conv.unreadForTeacher + 1 : 0,
      unreadForParent:
          sender.role == UserRole.teacher ? conv.unreadForParent + 1 : 0,
    );
    notifyListeners();
    await _persist();
  }
}
