import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/app_router.dart';
import 'package:myfirstapp/app/theme.dart';
import 'package:myfirstapp/feature/home_screen/home_viewmodel.dart';
import 'package:provider/provider.dart';

void main() {

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    ),
  );
}