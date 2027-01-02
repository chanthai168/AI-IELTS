import 'package:go_router/go_router.dart'; // ← add this
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/app_router.dart';
import 'package:myfirstapp/app/theme.dart';
import 'package:myfirstapp/common/storage/repository/shared_pre_repository.dart';
import 'package:myfirstapp/common/storage/shared_preference_service.dart';
import 'package:myfirstapp/feature/onboarding/onboarding_setting_service.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_database.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final prefsService = PreferencesService(prefs);
  final prefsRepo = PreferencesRepository(prefsService);

  final appSettings = AppSettings(prefsRepo);
  final onboarding = OnboardingSettings(prefsRepo);
  final phraseLearningDatabase = PhraseLearningDatabase();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: prefsRepo),
        Provider.value(value: phraseLearningDatabase),
        ChangeNotifierProvider<AppSettings>.value(value: appSettings),
        ChangeNotifierProvider<OnboardingSettings>.value(value: onboarding),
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
    _router = createRouter(context.read<OnboardingSettings>());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppSettings>().isDark;

    return MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
