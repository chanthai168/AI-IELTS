import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';
import 'package:myfirstapp/common/storage/shared_preference_service.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/new_phrase/service/cartesia_tts_service.dart';
import 'package:myfirstapp/feature/setting/view/widget/cartesia_voice_settings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppSettings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    settings = AppSettings(
      PreferencesRepository(PreferencesService(preferences)),
    );
  });

  test('saves named profiles and switches the active voice', () async {
    await settings.setCartesiaApiKey('test-key');
    await settings.addCartesiaVoiceProfile(name: 'Warm', voiceId: 'voice-warm');
    await settings.addCartesiaVoiceProfile(
      name: 'Clear',
      voiceId: 'voice-clear',
    );

    final secondProfile = settings.cartesiaVoiceProfiles.last;
    await settings.setActiveCartesiaVoiceProfile(secondProfile.id);

    expect(settings.cartesiaApiKey, 'test-key');
    expect(settings.activeCartesiaVoiceProfile?.name, 'Clear');

    await settings.removeCartesiaVoiceProfile(secondProfile.id);

    expect(settings.activeCartesiaVoiceProfile?.name, 'Warm');
    expect(settings.cartesiaVoiceProfiles, hasLength(1));
  });

  test('Cartesia request uses active voice and returns WAV bytes', () async {
    await settings.setCartesiaApiKey('test-key');
    await settings.addCartesiaVoiceProfile(name: 'Warm', voiceId: 'voice-warm');

    http.Request? capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response.bytes([82, 73, 70, 70], 200);
    });
    addTearDown(client.close);
    final service = CartesiaTtsService(settings: settings, httpClient: client);

    final audio = await service.synthesizeSpeech('A practice sentence.');

    expect(audio, [82, 73, 70, 70]);
    expect(capturedRequest?.url.host, 'api.cartesia.ai');
    expect(capturedRequest?.headers['Authorization'], 'Bearer test-key');
    expect(capturedRequest?.headers['Cartesia-Version'], '2026-08-14');
    final body = jsonDecode(capturedRequest!.body) as Map<String, dynamic>;
    expect(body['voice'], 'voice-warm');
    expect(body['transcript'], 'A practice sentence.');
    expect(body['output_format']['container'], 'wav');
  });

  test('Cartesia errors include details without disclosing API key', () async {
    await settings.setCartesiaApiKey('secret-test-key');
    await settings.addCartesiaVoiceProfile(name: 'Warm', voiceId: 'voice-warm');
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'error': {'message': 'Invalid voice ID.'},
        }),
        400,
      );
    });
    addTearDown(client.close);
    final service = CartesiaTtsService(settings: settings, httpClient: client);

    await expectLater(
      service.synthesizeSpeech('A practice sentence.'),
      throwsA(
        isA<http.ClientException>()
            .having(
              (error) => error.message,
              'message',
              contains('Invalid voice ID.'),
            )
            .having(
              (error) => error.message,
              'message',
              isNot(contains('secret-test-key')),
            ),
      ),
    );
  });

  testWidgets('adding a character profile does not break the settings tree', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppSettings>.value(
        value: settings,
        child: MaterialApp(
          home: Scaffold(
            body: ListView(children: [const CartesiaVoiceSettings()]),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add voice profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Character name'),
      'Test voice',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Cartesia voice ID'),
      'voice-test',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Test voice'), findsNWidgets(2));
    expect(settings.activeCartesiaVoiceProfile?.voiceId, 'voice-test');
  });
}
