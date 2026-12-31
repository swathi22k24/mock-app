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
  _AccountRecord({
    required this.user,
    required this.password,
  });

  UserModel user;
  String password;
}

/// Backend-level authentication, registration, and role-enforcement service.
class AuthService {
  static const _kUserIdKey = 'cc_user_id';
  static const _kLangKeyPrefix = 'cc_user_lang_';

  static final Map<String, _AccountRecord> _accounts = {
    'teacher@classconnect.edu': _AccountRecord(
      user: const UserModel(
        id: 't-101',
        name: 'Ms. Priya Sharma',
        email: 'teacher@classconnect.edu',
        role: UserRole.teacher,
        phoneNumber: '+91 98765 43210',
        profileDetail: 'Mathematics • Grade 8',
      ),
      password: 'Teacher123!',
    ),
    'parent@classconnect.edu': _AccountRecord(
      user: const UserModel(
        id: 'p-201',
        name: 'Mr. Arjun Nair',
        email: 'parent@classconnect.edu',
        role: UserRole.parent,
        phoneNumber: '+91 91234 56789',
        profileDetail: 'Aarav Nair • Grade 8A',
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
        final savedLang = prefs.getString('$_kLangKeyPrefix${record.user.id}');
        _currentUser = savedLang != null
            ? record.user.copyWith(preferredLanguage: savedLang)
            : record.user;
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

  /// Registers a new Teacher or Parent account and starts a session.
  Future<UserModel> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required String profileDetail,
    required UserRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (name.trim().isEmpty) {
      throw const AuthException('Full name is required.');
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (phoneNumber.trim().length < 7) {
      throw const AuthException('Please enter a valid phone number.');
    }
    if (password.length < 8) {
      throw const AuthException('Password must be at least 8 characters.');
    }
    if (password != confirmPassword) {
      throw const AuthException('Passwords do not match.');
    }
    if (profileDetail.trim().isEmpty) {
      throw AuthException(
        role == UserRole.teacher
            ? 'Please enter your subject or department.'
            : 'Please enter your child\'s name and grade.',
      );
    }
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final prefix = role == UserRole.teacher ? 't' : 'p';
    final newUser = UserModel(
      id: '$prefix-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      role: role,
      phoneNumber: phoneNumber.trim(),
      profileDetail: profileDetail.trim(),
    );

    _accounts[normalizedEmail] = _AccountRecord(user: newUser, password: password);
    _currentUser = newUser;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserIdKey, newUser.id);
    return newUser;
  }

  /// Simulates password recovery for an existing account.
  Future<void> requestPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (!_accounts.containsKey(normalizedEmail)) {
      throw const AuthException('No account found with this email address.');
    }
  }

  /// Updates the authenticated user's profile information.
  Future<UserModel> updateProfile({
    required String name,
    required String phoneNumber,
    required String profileDetail,
    required String preferredLanguage,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException('You must be signed in to update your profile.');
    }
    final updated = user.copyWith(
      name: name.trim(),
      phoneNumber: phoneNumber.trim(),
      profileDetail: profileDetail.trim(),
      preferredLanguage: preferredLanguage,
    );
    _accounts[user.email]?.user = updated;
    _currentUser = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_kLangKeyPrefix${user.id}', preferredLanguage);
    return updated;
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
