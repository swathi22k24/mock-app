class AppStrings {
  const AppStrings._(this.code);

  final String code;

  static AppStrings of(String languageCode) => AppStrings._(languageCode);

  static const Map<String, Map<String, String>> _localized = {
    'en': {
      'teacherDashboard': 'Teacher Dashboard',
      'parentDashboard': 'Parent Dashboard',
      'accountSettings': 'Account Settings',
      'signOut': 'Sign Out',
      'saveChanges': 'Save Changes',
      'homework': 'Homework',
      'notices': 'Notices & Announcements',
      'attendance': 'Attendance',
      'remarks': 'Progress & Remarks',
      'messages': 'Messages',
      'meetings': 'Meeting Requests',
      'search': 'Search Communication History',
      'welcome': 'Welcome',
    },
    'ta': {
      'teacherDashboard': 'ஆசிரியர் முகப்பு',
      'parentDashboard': 'பெற்றோர் முகப்பு',
      'accountSettings': 'கணக்கு அமைப்புகள்',
      'signOut': 'வெளியேறு',
      'saveChanges': 'மாற்றங்களைச் சேமி',
      'homework': 'வீட்டுப்பாடம்',
      'notices': 'அறிவிப்புகள்',
      'attendance': 'வருகைப் பதிவு',
      'remarks': 'முன்னேற்றக் குறிப்புகள்',
      'messages': 'செய்திகள்',
      'meetings': 'சந்திப்பு கோரிக்கைகள்',
      'search': 'தொடர்பு வரலாறு தேடல்',
      'welcome': 'வணக்கம்',
    },
    'hi': {
      'teacherDashboard': 'शिक्षक डैशबोर्ड',
      'parentDashboard': 'अभिभावक डैशबोर्ड',
      'accountSettings': 'खाता सेटिंग्स',
      'signOut': 'साइन आउट',
      'saveChanges': 'परिवर्तन सहेजें',
      'homework': 'गृहकार्य',
      'notices': 'सूचनाएं और घोषणाएं',
      'attendance': 'उपस्थिति',
      'remarks': 'प्रगति टिप्पणियाँ',
      'messages': 'संदेश',
      'meetings': 'मीटिंग अनुरोध',
      'search': 'संचार इतिहास खोजें',
      'welcome': 'स्वागत है',
    },
    'ar': {
      'teacherDashboard': 'لوحة المعلم',
      'parentDashboard': 'لوحة ولي الأمر',
      'accountSettings': 'إعدادات الحساب',
      'signOut': 'تسجيل الخروج',
      'saveChanges': 'حفظ التغييرات',
      'homework': 'الواجبات المنزلية',
      'notices': 'الإشعارات والإعلانات',
      'attendance': 'الحضور',
      'remarks': 'ملاحظات التقدم',
      'messages': 'الرسائل',
      'meetings': 'طلبات الاجتماعات',
      'search': 'بحث في سجل التواصل',
      'welcome': 'مرحباً',
    },
  };

  String get(String key) {
    return _localized[code]?[key] ?? _localized['en']![key] ?? key;
  }
}
