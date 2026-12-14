// lib/common/storage/repository/shared_pre_repository.dart
import 'package:myfirstapp/common/storage/shared_preference_service.dart';

class PreferencesRepository {
  final PreferencesService _prefs;

  PreferencesRepository(this._prefs);

  // ============ Public key constants (single source of truth) ============
  static const kOnboardingKey = 'onboarding_done';
  static const kDarkModeKey   = 'dark_mode';
  static const kLanguageKey   = 'language';
  static const kNameKey       = 'user_name';

  // ============ Generic typed access (used by any ViewModel) ============
  bool getBool(String key, {bool fallback = false}) =>
      _prefs.getBool(key, defaultValue: fallback);

  String getString(String key, {String fallback = ''}) =>
      _prefs.getString(key, defaultValue: fallback) ?? fallback;

  int getInt(String key, {int fallback = 0}) =>
      _prefs.getInt(key, defaultValue: fallback);

  double getDouble(String key, {double fallback = 0.0}) =>
      _prefs.getDouble(key, defaultValue: fallback);

  // =========== Setter ============
  
  Future<void> setBool(String key, bool value)   => _prefs.setBool(key, value);
  Future<void> setString(String key, String v)   => _prefs.setString(key, v);
  Future<void> setInt(String key, int v)         => _prefs.setInt(key, v);
  Future<void> setDouble(String key, double v)   => _prefs.setDouble(key, v);
  Future<void> remove(String key)                => _prefs.remove(key);

  // ============ Typed domain helpers (used by router + others) ============
  bool get isOnboardingDone => getBool(kOnboardingKey);
  Future<void> setOnboardingDone(bool done) => setBool(kOnboardingKey, done);

  bool get isDarkMode => getBool(kDarkModeKey);
  Future<void> setDarkMode(bool enabled) => setBool(kDarkModeKey, enabled);

  String get language => getString(kLanguageKey, fallback: 'en');
  Future<void> setLanguage(String code) => setString(kLanguageKey, code);

  // ============ Clear all ============
  Future<void> clearAll() => _prefs.clear();
}