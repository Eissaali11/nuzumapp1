import 'dart:ui';

enum AppLocaleMode { system, arabic, english }

AppLocaleMode appLocaleModeFromStorage(String? value) {
  switch (value) {
    case 'arabic':
      return AppLocaleMode.arabic;
    case 'english':
      return AppLocaleMode.english;
    default:
      return AppLocaleMode.system;
  }
}

Locale? appLocaleForMode(AppLocaleMode mode) {
  switch (mode) {
    case AppLocaleMode.system:
      return null;
    case AppLocaleMode.arabic:
      return const Locale('ar');
    case AppLocaleMode.english:
      return const Locale('en');
  }
}
