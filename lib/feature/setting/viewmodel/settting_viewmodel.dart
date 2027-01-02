import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';
import 'package:myfirstapp/feature/setting/model/cartesia_voice_profile.dart';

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
  String get model => _repo.getString('ai_model_ref', fallback: "gemini-3.5-flash-lite");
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

    static const _cartesiaApiKey = 'cartesia_api_key';
    static const _cartesiaProfilesKey = 'cartesia_voice_profiles';
    static const _activeCartesiaProfileKey = 'cartesia_active_voice_profile';

    String get cartesiaApiKey => _repo.getString(_cartesiaApiKey);

    List<CartesiaVoiceProfile> get cartesiaVoiceProfiles {
      final raw = _repo.getString(_cartesiaProfilesKey);
      if (raw.isEmpty) return <CartesiaVoiceProfile>[];

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Saved Cartesia voice profiles are invalid.');
      }
      return decoded
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException(
                'Saved Cartesia voice profiles are invalid.',
              );
            }
            return CartesiaVoiceProfile.fromJson(item);
          })
          .toList();
    }

    String? get activeCartesiaVoiceProfileId {
      final id = _repo.getString(_activeCartesiaProfileKey);
      if (id.isEmpty) return null;
      return cartesiaVoiceProfiles.any((profile) => profile.id == id) ? id : null;
    }

    CartesiaVoiceProfile? get activeCartesiaVoiceProfile {
      final activeId = activeCartesiaVoiceProfileId;
      if (activeId == null) return null;
      for (final profile in cartesiaVoiceProfiles) {
        if (profile.id == activeId) return profile;
      }
      return null;
    }

    Future<void> setCartesiaApiKey(String value) async {
      await _repo.setString(_cartesiaApiKey, value.trim());
      notifyListeners();
    }

    Future<void> addCartesiaVoiceProfile({
      required String name,
      required String voiceId,
    }) async {
      final cleanName = name.trim();
      final cleanVoiceId = voiceId.trim();
      if (cleanName.isEmpty || cleanVoiceId.isEmpty) {
        throw ArgumentError('A voice name and Cartesia voice ID are required.');
      }

      final profiles = cartesiaVoiceProfiles;
      if (profiles.any((profile) => profile.voiceId == cleanVoiceId)) {
        throw ArgumentError('That Cartesia voice ID is already saved.');
      }

      final profile = CartesiaVoiceProfile(
        id: cleanVoiceId,
        name: cleanName,
        voiceId: cleanVoiceId,
      );
      profiles.add(profile);
      await _saveCartesiaProfiles(profiles);
      if (activeCartesiaVoiceProfileId == null) {
        await _repo.setString(_activeCartesiaProfileKey, profile.id);
      }
      notifyListeners();
    }

    Future<void> removeCartesiaVoiceProfile(String profileId) async {
      final wasActive = activeCartesiaVoiceProfileId == profileId;
      final profiles = cartesiaVoiceProfiles
          .where((profile) => profile.id != profileId)
          .toList();
      if (profiles.length == cartesiaVoiceProfiles.length) return;

      await _saveCartesiaProfiles(profiles);
      if (wasActive) {
        await _repo.setString(
          _activeCartesiaProfileKey,
          profiles.isEmpty ? '' : profiles.first.id,
        );
      }
      notifyListeners();
    }

    Future<void> setActiveCartesiaVoiceProfile(String profileId) async {
      if (!cartesiaVoiceProfiles.any((profile) => profile.id == profileId)) {
        throw ArgumentError.value(
          profileId,
          'profileId',
          'Choose a saved Cartesia voice profile.',
        );
      }
      await _repo.setString(_activeCartesiaProfileKey, profileId);
      notifyListeners();
    }

    Future<void> _saveCartesiaProfiles(
      List<CartesiaVoiceProfile> profiles,
    ) async {
      await _repo.setString(
        _cartesiaProfilesKey,
        jsonEncode(profiles.map((profile) => profile.toJson()).toList()),
      );
    }
}