import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

/// SharedPreferences provider
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

/// Language provider
final languageProvider = StateNotifierProvider<LanguageNotifier, String>((ref) {
  return LanguageNotifier(ref);
});

class LanguageNotifier extends StateNotifier<String> {
  final Ref _ref;
  
  LanguageNotifier(this._ref) : super(AppConstants.languageEnglish) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    state = prefs.getString(AppConstants.keyLanguage) ?? AppConstants.languageEnglish;
  }

  Future<void> setLanguage(String language) async {
    state = language;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    await prefs.setString(AppConstants.keyLanguage, language);
  }
}

/// Theme provider (light/dark)
final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier(ref);
});

class ThemeNotifier extends StateNotifier<bool> {
  final Ref _ref;
  // false = light, true = dark
  
  ThemeNotifier(this._ref) : super(false) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    state = prefs.getBool(AppConstants.keyTheme) ?? false;
  }

  Future<void> setDarkMode(bool isDark) async {
    state = isDark;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(AppConstants.keyTheme, isDark);
  }

  void toggleTheme() {
    setDarkMode(!state);
  }
}
