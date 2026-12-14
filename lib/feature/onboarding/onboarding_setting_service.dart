import 'package:flutter/widgets.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';

class OnboardingSettings extends ChangeNotifier {
  OnboardingSettings(this._repo);
  final PreferencesRepository _repo;

  bool get onboarded => _repo.isOnboardingDone; 

  Future<void> complete() async {
    await _repo.setOnboardingDone(true); 
    notifyListeners();
  }

  Future<void> addGeminiApiKey(String value) async {
    await _repo.setString(GeminiKey.keyRef, value);
  }

  Future<void> unComplete() async {
    await _repo.setOnboardingDone(false); 
    notifyListeners();
  }
}