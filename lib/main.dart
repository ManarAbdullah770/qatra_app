import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/constants/app_theme.dart';
import 'core/storage/local_storage_service.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/shell/presentation/screens/main_shell.dart';
import 'features/reports/presentation/screens/report_screen.dart';
import 'features/incidents/presentation/screens/neighborhood_status_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Init local storage (device key)
  await LocalStorageService.init();

  runApp(
    const ProviderScope(
      child: QatraApp(),
    ),
  );
}

class QatraApp extends StatelessWidget {
  const QatraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'قطرة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,

      // RTL Arabic locale
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Force RTL text direction globally + constrain width for wide screens
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child!,
            ),
          ),
        );
      },

      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/home': (_) => const MainShell(
              pages: [
                ReportScreen(),
                NeighborhoodStatusScreen(),
              ],
            ),
      },
    );
  }
}