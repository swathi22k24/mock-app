class AppLanguage {
  const AppLanguage({required this.code, required this.name});

  final String code;
  final String name;

  static const List<AppLanguage> supported = [
    AppLanguage(code: 'en', name: 'English'),
    AppLanguage(code: 'ta', name: 'Tamil'),
    AppLanguage(code: 'hi', name: 'Hindi'),
    AppLanguage(code: 'te', name: 'Telugu'),
    AppLanguage(code: 'ml', name: 'Malayalam'),
    AppLanguage(code: 'kn', name: 'Kannada'),
  ];

  static String labelFor(String code) {
    return supported
        .firstWhere((l) => l.code == code, orElse: () => supported.first)
        .name;
  }
}
