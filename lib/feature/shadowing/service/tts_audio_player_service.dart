import 'dart:async';
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';

class TtsAudioPlayer {
  TtsAudioPlayer({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  Future<void> playBytes(
    Uint8List audioBytes, {
    String extension = 'wav',
  }) async {
    final mimeType = extension == 'mp3' ? 'audio/mpeg' : 'audio/wav';
    await _player.stop();
    final playbackError = Completer<Object>();
    final errorSubscription = _player.errorStream.listen((error) {
      if (!playbackError.isCompleted) {
        playbackError.complete(error);
      }
    });

    try {
      // Plays from memory: no temp file, no path_provider.
      await _player.setAudioSource(
        AudioSource.uri(Uri.dataFromBytes(audioBytes, mimeType: mimeType)),
      );
      await Future.any<void>([
        _player.play(),
        playbackError.future.then<void>((error) => throw error),
      ]);
    } finally {
      await errorSubscription.cancel();
    }
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}