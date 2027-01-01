import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:mp_audio_stream/mp_audio_stream.dart';
import 'package:myfirstapp/feature/speech_to_speech/model/casual_chat_models.dart';
import 'package:record/record.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class CasualLiveAudioService {
  final String apiKey;
  final String liveModel;

  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  StreamSubscription<Uint8List>? _micSubscription;
  Timer? _playbackEndTimer;

  final AudioRecorder _recorder = AudioRecorder();
  late final AudioStream _audioStream = getAudioStream();
  bool _isAudioStreamInitialized = false;

  // Isolated user-only PCM buffer (16kHz, 16-bit, mono) for evaluation
  final BytesBuilder _userAudioBuffer = BytesBuilder(copy: false);

  final StringBuffer _currentUserUtterance = StringBuffer();
  final StringBuffer _currentAiUtterance = StringBuffer();

  bool _isConnected = false;
  bool _isAiSpeaking = false;
  bool _isMuted = false;
  bool _ignoreNextTurnComplete = false;
  DateTime? _estimatedPlaybackEnd;

  // Callbacks to ViewModel
  VoidCallback? onSetupComplete;
  void Function(bool isAiSpeaking)? onAiSpeakingChanged;
  void Function(ChatTurnTranscript transcript)? onTranscriptAdded;
  void Function(String text, {required bool isUser})? onLiveTranscriptUpdated;
  VoidCallback? onCompletedExchangeTurn;
  void Function(String error)? onError;

  CasualLiveAudioService({
    required this.apiKey,
    this.liveModel = 'models/gemini-3.8-live',
  });

  bool get isAiSpeaking => _isAiSpeaking;
  bool get isMuted => _isMuted;

  /// Initializes the WebAudio / native PCM stream.
  /// Call this directly inside your "Start" button tap handler before awaiting
  /// permissions/WebSocket so Web browsers unlock AudioContext on user gesture.
  void initAudioOutput() {
    if (_isAudioStreamInitialized) return;
    _audioStream.init(
      sampleRate: 24000,
      channels: 1,
      bufferMilliSec: 10000,
      waitingBufferMilliSec: 80,
      fadeOnExhaust: true,
    );
    if (kIsWeb) {
      _audioStream.resume();
    }
    _isAudioStreamInitialized = true;
  }

  void _resetAudioOutput() {
    _playbackEndTimer?.cancel();
    _estimatedPlaybackEnd = null;
    if (_isAudioStreamInitialized) {
      _audioStream.uninit();
      _isAudioStreamInitialized = false;
    }
    initAudioOutput();
  }

  Future<void> startLiveSession({
    required String domain,
    required FirstSpeaker firstSpeaker,
    String systemPrompt = "",
  }) async {
    initAudioOutput();
    await stopSession();

    _userAudioBuffer.clear();
    _currentUserUtterance.clear();
    _currentAiUtterance.clear();
    _isAiSpeaking = false;
    _isMuted = false;

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      onError?.call('Microphone permission is required for voice chat.');
      return;
    }

    final uri = Uri.parse(
      'wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent?key=$apiKey',
    );

    try {
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;
      _isConnected = true;

      _wsSubscription = _channel!.stream.listen(
        (rawMessage) => _handleServerMessage(rawMessage, firstSpeaker),
        onError: (err) => onError?.call('Live connection error: $err'),
        onDone: () {
          _isConnected = false;
        },
      );

      final parts =
          'You are a friendly, natural English conversation partner helping the user practice spoken fluency on the IELTS-related topic: "$domain". '
          'Keep your responses conversational, engaging, and concise (2-3 sentences max per turn) so the user gets maximum speaking time. '
          'Ask open-ended follow-up questions naturally.';

      final setupPayload = {
        'setup': {
          'model': liveModel,
          'generationConfig': {
            'responseModalities': ['AUDIO'],
            'speechConfig': {
              'voiceConfig': {
                'prebuiltVoiceConfig': {'voiceName': 'Aoede'},
              },
            },
          },
          'inputAudioTranscription': {},
          'outputAudioTranscription': {},
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt == "" ? parts : systemPrompt},
            ],
          },
        },
      };

      _channel!.sink.add(jsonEncode(setupPayload));
    } catch (e) {
      onError?.call('Failed to connect to Gemini Live: $e');
    }
  }

  Future<void> _handleServerMessage(
    dynamic rawMessage,
    FirstSpeaker firstSpeaker,
  ) async {
    final String textData = rawMessage is Uint8List
        ? utf8.decode(rawMessage)
        : rawMessage.toString();

    final Map<String, dynamic> data = jsonDecode(textData);

    if (data.containsKey('setupComplete')) {
      onSetupComplete?.call();
      await _startMicrophoneCapture();

      if (firstSpeaker == FirstSpeaker.aiFirst) {
        _ignoreNextTurnComplete = true;
        _channel?.sink.add(
          jsonEncode({
            'clientContent': {
              'turns': [
                {
                  'role': 'user',
                  'parts': [
                    {
                      'text': 'Start our conversation now with a warm greeting and an engaging opening question about the topic.',
                    },
                  ],
                },
              ],
              'turnComplete': true,
            },
          }),
        );
      }
      return;
    }

    final serverContent = data['serverContent'] as Map<String, dynamic>?;
    if (serverContent == null) return;

    // 1. User interrupted AI (barge-in) -> immediately flush queued PCM audio
    if (serverContent['interrupted'] == true) {
      _resetAudioOutput();
      _flushAiUtteranceIfNeeded();
      _setAiSpeaking(false);
      return;
    }

    // 2. Streamed user speech transcription
    final inputTrans =
        serverContent['inputTranscription'] as Map<String, dynamic>?;
    if (inputTrans != null && inputTrans['text'] != null) {
      _currentUserUtterance.write(inputTrans['text']);
      onLiveTranscriptUpdated?.call(
        _currentUserUtterance.toString(),
        isUser: true,
      );
    }

    // 3. Streamed AI speech transcription -> updates UI live as audio plays
    final outputTrans =
        serverContent['outputTranscription'] as Map<String, dynamic>?;
    if (outputTrans != null && outputTrans['text'] != null) {
      _currentAiUtterance.write(outputTrans['text']);
      onLiveTranscriptUpdated?.call(
        _currentAiUtterance.toString(),
        isUser: false,
      );
    }

    // 4. Push AI 24kHz PCM chunks immediately to the stream
    final modelTurn = serverContent['modelTurn'] as Map<String, dynamic>?;
    if (modelTurn != null) {
      final parts = modelTurn['parts'] as List<dynamic>? ?? [];
      for (final part in parts) {
        final inlineData = part['inlineData'] as Map<String, dynamic>?;
        if (inlineData != null && inlineData['data'] != null) {
          _flushUserUtteranceIfNeeded();
          _setAiSpeaking(true);

          final pcmBytes = base64Decode(inlineData['data'] as String);
          _pushPcmChunk(pcmBytes);
        }
      }
    }

    // 5. AI finished generating its turn
    if (serverContent['turnComplete'] == true) {
      _flushUserUtteranceIfNeeded();
      _flushAiUtteranceIfNeeded();
      _scheduleTurnCompletionAfterPlayback();
    }
  }

  /// Pushes 24kHz 16-bit mono PCM bytes to mp_audio_stream and tracks remaining playback duration.
  void _pushPcmChunk(Uint8List pcmBytes) {
    if (!_isAudioStreamInitialized) {
      initAudioOutput();
    }

    final float32Samples = _pcm16ToFloat32(pcmBytes);
    _audioStream.push(float32Samples);

    // 24,000 samples/sec -> calculate exact duration of this chunk in milliseconds
    final chunkDurationMs = (float32Samples.length / 24.0).round();
    final now = DateTime.now();
    final baseTime =
        (_estimatedPlaybackEnd != null && _estimatedPlaybackEnd!.isAfter(now))
        ? _estimatedPlaybackEnd!
        : now;
    _estimatedPlaybackEnd = baseTime.add(
      Duration(milliseconds: chunkDurationMs),
    );
  }

  /// Waits until the remaining buffered PCM finishes playing before marking the turn finished.
  void _scheduleTurnCompletionAfterPlayback() {
    _playbackEndTimer?.cancel();
    final now = DateTime.now();
    final remaining =
        _estimatedPlaybackEnd != null && _estimatedPlaybackEnd!.isAfter(now)
        ? _estimatedPlaybackEnd!.difference(now)
        : Duration.zero;

    _playbackEndTimer = Timer(remaining, () {
      _estimatedPlaybackEnd = null;
      _setAiSpeaking(false);
      _handleTurnFinished();
    });
  }

  Float32List _pcm16ToFloat32(Uint8List pcmBytes) {
    final byteData = ByteData.sublistView(pcmBytes);
    final sampleCount = pcmBytes.lengthInBytes ~/ 2;
    final float32 = Float32List(sampleCount);

    for (int i = 0; i < sampleCount; i++) {
      final int16 = byteData.getInt16(i * 2, Endian.little);
      float32[i] = int16 / 32768.0;
    }
    return float32;
  }

  void _handleTurnFinished() {
    if (_ignoreNextTurnComplete) {
      _ignoreNextTurnComplete = false;
    } else {
      onCompletedExchangeTurn?.call();
    }
  }

  Future<void> _startMicrophoneCapture() async {
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
        androidConfig: AndroidRecordConfig(
          audioSource: AndroidAudioSource.voiceCommunication,
          speakerphone: true,
          audioManagerMode: AudioManagerMode.modeInCommunication,
        ),
      ),
    );

    _micSubscription = stream.listen((Uint8List pcmChunk) {
      if (!_isConnected || _isMuted) return;

      // 1. Stream live mic audio to Gemini WebSocket
      _channel?.sink.add(
        jsonEncode({
          'realtimeInput': {
            'audio': {
              'data': base64Encode(pcmChunk),
              'mimeType': 'audio/pcm;rate=16000',
            },
          },
        }),
      );

      // 2. Append ONLY clean user audio when AI is not playing back
      if (!_isAiSpeaking) {
        _userAudioBuffer.add(pcmChunk);
      }
    });
  }

  void _setAiSpeaking(bool speaking) {
    if (_isAiSpeaking != speaking) {
      _isAiSpeaking = speaking;
      onAiSpeakingChanged?.call(speaking);
    }
  }

  void _flushUserUtteranceIfNeeded() {
    final text = _currentUserUtterance.toString().trim();
    if (text.isNotEmpty) {
      onLiveTranscriptUpdated?.call('', isUser: true);
      onTranscriptAdded?.call(ChatTurnTranscript(isUser: true, text: text));
      _currentUserUtterance.clear();
    }
  }

  void _flushAiUtteranceIfNeeded() {
    final text = _currentAiUtterance.toString().trim();
    if (text.isNotEmpty) {
      onLiveTranscriptUpdated?.call('', isUser: false);
      onTranscriptAdded?.call(ChatTurnTranscript(isUser: false, text: text));
      _currentAiUtterance.clear();
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
  }

  /// Packages the isolated 16kHz 16-bit mono user PCM buffer into a valid WAV file.
  Uint8List exportUserWavBytes() {
    return _wrapPcmAsWav(_userAudioBuffer.toBytes(), sampleRate: 16000);
  }

  Uint8List _wrapPcmAsWav(
    Uint8List pcmBytes, {
    required int sampleRate,
    int numChannels = 1,
    int bitsPerSample = 16,
  }) {
    final int byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
    final int blockAlign = numChannels * (bitsPerSample ~/ 8);
    final int dataSize = pcmBytes.length;
    final int chunkSize = 36 + dataSize;

    final header = ByteData(44);
    header.setUint32(0, 0x52494646, Endian.big); // "RIFF"
    header.setUint32(4, chunkSize, Endian.little);
    header.setUint32(8, 0x57415645, Endian.big); // "WAVE"
    header.setUint32(12, 0x666d7420, Endian.big); // "fmt "
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little); // PCM
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, bitsPerSample, Endian.little);
    header.setUint32(36, 0x64617461, Endian.big); // "data"
    header.setUint32(40, dataSize, Endian.little);

    final wavBuilder = BytesBuilder(copy: false)
      ..add(header.buffer.asUint8List())
      ..add(pcmBytes);

    return wavBuilder.toBytes();
  }

  Future<void> stopSession() async {
    _isConnected = false;
    _playbackEndTimer?.cancel();
    _estimatedPlaybackEnd = null;
    if (_isAudioStreamInitialized) {
      _audioStream.uninit();
      _isAudioStreamInitialized = false;
    }
    await _micSubscription?.cancel();
    _micSubscription = null;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    await _wsSubscription?.cancel();
    _wsSubscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> dispose() async {
    await stopSession();
    await _recorder.dispose();
  }
}
