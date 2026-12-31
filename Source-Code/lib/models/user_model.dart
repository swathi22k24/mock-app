import '../core/enums.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phoneNumber = '',
    this.profileDetail = '',
    this.preferredLanguage = 'en',
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String phoneNumber;
  final String profileDetail; // Subject/Department for Teacher, Child/Grade for Parent
  final String preferredLanguage;

  UserModel copyWith({
    String? name,
    String? phoneNumber,
    String? profileDetail,
    String? preferredLanguage,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileDetail: profileDetail ?? this.profileDetail,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}
