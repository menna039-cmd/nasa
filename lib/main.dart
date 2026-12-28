import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_settings.dart';
import 'core/app_theme.dart';
import 'core/space_scene.dart';
import 'features/onboarding/presentation/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final settings = AppSettings();
    await settings.load();
    runApp(ChangeNotifierProvider.value(value: settings, child: const AstroApp()));
  } catch (e) {
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text('Startup error: $e')))));
  }
}

class AstroApp extends StatelessWidget {
  const AstroApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return MaterialApp(
      title: 'AstroDaily',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // One sky lives behind all pages, so it never restarts between them.
      builder: (_, child) => SpaceBackground(child: child!),
      home: const SplashScreen(),
    );
  }
}
