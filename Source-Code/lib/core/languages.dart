import 'package:material_ui/material_ui.dart';

class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    this.isRtl = false,
  });

  final String code;
  final String name;
  final bool isRtl;

  static const List<AppLanguage> supported = [
    AppLanguage(code: 'en', name: 'English'),
    AppLanguage(code: 'ta', name: 'Tamil'),
    AppLanguage(code: 'hi', name: 'Hindi'),
    AppLanguage(code: 'te', name: 'Telugu'),
    AppLanguage(code: 'ml', name: 'Malayalam'),
    AppLanguage(code: 'kn', name: 'Kannada'),
    AppLanguage(code: 'ar', name: 'Arabic', isRtl: true),
  ];

  static AppLanguage byCode(String code) {
    return supported.firstWhere(
      (l) => l.code == code,
      orElse: () => supported.first,
    );
  }

  static String labelFor(String code) => byCode(code).name;

  static TextDirection directionFor(String code) =>
      byCode(code).isRtl ? TextDirection.rtl : TextDirection.ltr;
}
