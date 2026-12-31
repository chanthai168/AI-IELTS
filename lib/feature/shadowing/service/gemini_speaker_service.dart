import 'dart:convert';
import 'dart:core';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';

class GeminiSpeakerService {
  final String domain;
  final String proficiencyLevel;
  final AppSettings _settings;

  /// Keeps prior lines available so the model can avoid repeating them.
  final List _conversationHistory = [];

  GeminiSpeakerService({
    required this._settings,
    this.domain = 'project presentation',
    this.proficiencyLevel = 'upper-intermediate (B2)',
  });

  /// Builds the system instruction for natural, varied shadowing lines.
  String get _systemPrompt => '''
  You are a fluent, natural English speaker modeling realistic spoken lines for a learner to repeat aloud.

  Context & Constraints:
  - Domain: $domain. Stay inside realistic situations, topics, and vocabulary for this domain.
  - Target Level: $proficiencyLevel. Match the vocabulary, sentence structure, and natural idioms to this proficiency level—authentic and conversational, never stiff or overly academic.
  - Length: Output ONLY 1 to 2 natural, spoken sentences per turn. Keep total length comfortable to repeat aloud in one or two breaths (roughly 12–28 words total).
  - Formatting: Plain spoken text ONLY. Do NOT include quotation marks, bullet points, translations, phonetic guides, or introductory remarks.
  ''';


  /// Fetches the next 1–2 spoken sentences for the user to repeat.
  /// Optionally pass a [stageHint] like "opening", "explaining a delay", or "Q&A transition".
  Future<String> getNextSentence({String? stageHint}) async {
  final userPrompt = stageHint != null && stageHint.trim().isNotEmpty
      ? 'Give me 1 to 2 spoken sentences for "$domain", focusing on: $stageHint. Make this a fresh practice item.'
      : 'Give me 1 to 2 natural spoken sentences in the "$domain" domain as a fresh practice item.';

    _conversationHistory.add({
      'role': 'user',
      'parts': [
        {'text': userPrompt}
      ],
    });

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${_settings.model}:generateContent?key=${_settings.apiKey}',
    );

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': _systemPrompt}
        ]
      },
      'contents': _conversationHistory,
      'generationConfig': {
        'temperature': 1.0,
        'maxOutputTokens': 256,
      },
    });

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      // Remove the failed turn so history stays valid
      _conversationHistory.removeLast();
      throw Exception(
        'Gemini API error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;

    if (candidates == null || candidates.isEmpty) {
      _conversationHistory.removeLast();
      throw Exception('No response returned from Gemini.');
    }

    final text = (candidates.first['content']['parts'] as List<dynamic>)
        .map((part) => part['text'] ?? '')
        .join('')
        .trim();

    // Save model response to maintain presentation flow across turns
    _conversationHistory.add({
      'role': 'model',
      'parts': [
        {'text': text}
      ],
    });

    return text;
  }

  /// Resets the presentation flow to start a fresh session.
  void resetSession() {
    _conversationHistory.clear();
  }
}