import 'dart:typed_data';

import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_audio_player_service.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_service.dart';

/// Text -> speech -> speaker, for listening tasks.
///
/// Synthesis and playback are separate so the view model can synthesize the
/// next task in the background and replay a cached clip without paying for
/// another TTS call.
class ListeningAudioService {
  ListeningAudioService({
    required this._settings,
    this.voice = 'Sulafat',
    this.tone = 'clear, natural and conversational',
  });

  final AppSettings _settings;
  final String voice;
  final String tone;

  TtsAudioPlayer? _player;

  /// Returns WAV bytes for [text].
  Future<Uint8List> synthesize(String text) async {
    final tts = GeminiTtsService(settings: _settings);
    try {
      final bytes = await tts.synthesizeSpeech(
        text: text.trim(),
        characterId: voice,
        tone: tone,
      );
      return Uint8List.fromList(bytes);
    } finally {
      tts.dispose();
    }
  }

  /// Completes when playback finishes (or is stopped via [stop]).
  Future<void> play(Uint8List wavBytes) async {
    await stop();
    final player = TtsAudioPlayer();
    _player = player;
    try {
      await player.playBytes(wavBytes, extension: 'wav');
    } catch (_) {
      // If stop() disposed the player on purpose, that's not an error.
      if (identical(_player, player)) rethrow;
    } finally {
      if (identical(_player, player)) {
        _player = null;
        await player.dispose();
      }
    }
  }

  Future<void> stop() async {
    final player = _player;
    _player = null;
    if (player != null) await player.dispose();
  }

  Future<void> dispose() => stop();
}
