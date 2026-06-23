import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  static const String _keyLanguage = 'app_language';

  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'id': 'Bahasa Indonesia',
  };

  static final ValueNotifier<String> languageNotifier = ValueNotifier('en');

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    languageNotifier.value = prefs.getString(_keyLanguage) ?? 'en';
  }

  static Future<void> setLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, code);
    languageNotifier.value = code;
  }

  static String get currentLanguageLabel =>
      supportedLanguages[languageNotifier.value] ?? 'English';
}
