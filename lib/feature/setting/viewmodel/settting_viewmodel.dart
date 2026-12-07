import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';

class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs);
  final PreferencesRepository _prefs;

  bool   get onboarded => _prefs.isOnboardingDone;          
  String get name      => _prefs.getString(PreferencesRepository.kNameKey);
  bool   get isDark    => _prefs.isDarkMode;
  String get language  => _prefs.language;

  Future<void> setName(String v) async {
    await _prefs.setString(PreferencesRepository.kNameKey, v);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _prefs.setOnboardingDone(true);                   
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool enabled) async {
    await _prefs.setDarkMode(enabled);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await _prefs.setLanguage(code);
    notifyListeners();
  }
  
  Future<void> resetOnboarding() async {
  await _prefs.setOnboardingDone(false);
  notifyListeners();
}
}