import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';

class AppSettings extends ChangeNotifier {
  AppSettings(this._repo);

  final PreferencesRepository _repo;
        
  String get name      => _repo.getString(PreferencesRepository.kNameKey);
  bool   get isDark    => _repo.isDarkMode;
  String get language  => _repo.language;

  
  Future<void> setName(String v) async {
    await _repo.setString(PreferencesRepository.kNameKey, v);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool enabled) async {
    await _repo.setDarkMode(enabled);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await _repo.setLanguage(code);
    notifyListeners();
  }

  /// ==================== AI config ================ 
  String get apiKey => _repo.getString(GeminiKey.keyRef, fallback: "");
  String get model => _repo.getString('ai_model_ref', fallback: "gemini-3.1-flash-lite");
  String get evaluationModel => _repo.getString('ai_eval_model_ref', fallback: "gemini-3.1-flash-lite");
  String get liveMedel => _repo.getString('live_model_ref', fallback: "models/gemini-3.8-live");
  String get ttsModel => _repo.getString('tts_model_ref', fallback: "gemini-3.8-flash-lite-tts");
  String get sttModel => _repo.getString('stt_model_ref', fallback: "gemini-3.5-transcribe");

  Future<void> setApiKey(String value) async {
    await _repo.setString(GeminiKey.keyRef, value.trim());
    notifyListeners();
  }

  Future<void> setModel(String value) async {
    await _repo.setString('ai_model_ref', value);
    notifyListeners();
  }
  
  Future<void> setTtsModel(String value) async {
    await _repo.setString('tts_model_ref', value);
    notifyListeners();
  }

  Future<void> setSttModel(String value) async {
    await _repo.setString('stt_model_ref', value);
    notifyListeners();
  }

  Future<void> setEvaluationModel(String value) async {
    await _repo.setString('ai_eval_model_ref', value);
    notifyListeners();
  }
    Future<void> setLiveModel(String value) async {
    await _repo.setString('live_model_ref', value);
    notifyListeners();
  }
}