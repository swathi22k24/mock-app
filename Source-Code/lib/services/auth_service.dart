import 'package:shared_preferences/shared_preferences.dart';

import '../core/enums.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UnauthorizedRoleException implements Exception {
  const UnauthorizedRoleException(this.message);
  final String message;

  @override
  String toString() => message;
}

class _AccountRecord {
  const _AccountRecord({
    required this.user,
    required this.password,
  });

  final UserModel user;
  final String password;
}

/// Backend-level authentication and role-enforcement service.
class AuthService {
  static const _kUserIdKey = 'cc_user_id';

  static final Map<String, _AccountRecord> _accounts = {
    'teacher@classconnect.edu': const _AccountRecord(
      user: UserModel(
        id: 't-101',
        name: 'Ms. Priya Sharma',
        email: 'teacher@classconnect.edu',
        role: UserRole.teacher,
      ),
      password: 'Teacher123!',
    ),
    'parent@classconnect.edu': const _AccountRecord(
      user: UserModel(
        id: 'p-201',
        name: 'Mr. Arjun Nair',
        email: 'parent@classconnect.edu',
        role: UserRole.parent,
      ),
      password: 'Parent123!',
    ),
  };

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  /// Restores a previously persisted session if one exists.
  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_kUserIdKey);
    if (savedId == null) return null;

    for (final record in _accounts.values) {
      if (record.user.id == savedId) {
        _currentUser = record.user;
        return _currentUser;
      }
    }
    return null;
  }

  /// Authenticates a user and enforces that their account matches [expectedRole].
  Future<UserModel> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      throw const AuthException('Please enter your password.');
    }

    final record = _accounts[normalizedEmail];
    if (record == null || record.password != password) {
      throw const AuthException('Invalid email or password.');
    }

    // Backend-level role enforcement: prevent cross-role login.
    if (record.user.role != expectedRole) {
      throw AuthException(
        'Access denied: this account is registered as a ${record.user.role.label}, '
        'not a ${expectedRole.label}.',
      );
    }

    _currentUser = record.user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserIdKey, record.user.id);
    return record.user;
  }

  /// Backend-level permission guard for role-restricted resources/dashboards.
  void requireRole(UserRole requiredRole) {
    final user = _currentUser;
    if (user == null) {
      throw const UnauthorizedRoleException('Authentication required.');
    }
    if (user.role != requiredRole) {
      throw UnauthorizedRoleException(
        'Forbidden: ${requiredRole.label} role required.',
      );
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserIdKey);
  }
}
