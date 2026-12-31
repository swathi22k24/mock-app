import '../core/enums.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.preferredLanguage = 'en',
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String preferredLanguage;
}
