import 'package:go_router/go_router.dart';   // ← add this
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/app_router.dart';
import 'package:myfirstapp/app/theme.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';
import 'package:myfirstapp/common/storage/shared_preference_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/content_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_audio_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_evaluation_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_quiz_service.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final prefsService = PreferencesService(prefs);
  final prefsRepo = PreferencesRepository(prefsService);
  final appSettings = AppSettings(prefsRepo);

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ListeningContentService(apiKey: GeminiKey.geminiKey)),
        Provider(create: (_) => ListeningQuizService(apiKey: GeminiKey.geminiKey)),
        Provider(create: (_) => ListeningEvaluationService(apiKey: GeminiKey.geminiKey)),
        Provider(
          create: (_) => ListeningAudioService(),
          dispose: (_, audio) => audio.dispose(),
        ),
        Provider(create: (_) => prefsRepo),
        ChangeNotifierProvider<AppSettings>.value(value: appSettings),
      ],
      child: const MyApp(), // ← no more Consumer here
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Provider is an ancestor → read is safe here
    _router = createRouter(context.read<AppSettings>());
  }

  @override
  Widget build(BuildContext context) {
    return  Selector<AppSettings,bool>(
      selector: (_,settings) => settings.isDark,
      builder: (context, isDark, _) {
        return MaterialApp.router(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          routerConfig: _router, // ← stable instance, but refreshes via refreshListenable
        );
      },
    );
  }
}