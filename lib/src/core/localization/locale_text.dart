import 'dart:ui';

/// Explicit override — set by AppState when the user picks a locale.
/// When null, falls back to `PlatformDispatcher.instance.locale`.
String? _localeOverride;

void setLocaleTextOverride(String? languageCode) {
  _localeOverride = languageCode;
}

String localeText({required String ar, required String en}) {
  final languageCode =
      _localeOverride ?? PlatformDispatcher.instance.locale.languageCode;
  return languageCode.toLowerCase() == 'ar' ? ar : en;
}
