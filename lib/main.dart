import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:ui';
import 'l10n/app_localizations.dart';
import 'providers/theme_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/language_provider.dart';
import 'screens/main_screen.dart';
import 'screens/login_screen.dart';
import 'services/game_service.dart';
import 'services/user_room_service.dart';
import 'services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp();

  // Crashlytics — يسجّل كراشات Flutter
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Crashlytics — يسجّل كراشات Dart async
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await UserService.ensureUserExists();
    await UserRoomService.ensureRoomExists();
  }

  await GameService().init();

  runApp(const TalkBeeApp());
}

class TalkBeeApp extends StatelessWidget {
  const TalkBeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, langProvider, _) {
          SystemChrome.setSystemUIOverlayStyle(
            themeProvider.isDarkMode
                ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: const Color(0xFF1E1E1E),
            )
                : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.white,
            ),
          );
          return MaterialApp(
            title: 'TalkBee',
            debugShowCheckedModeBanner: false,
            locale: langProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode:
            themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: FirebaseAuth.instance.currentUser != null
                ? const MainScreen()
                : const LoginScreen(),
          );
        },
      ),
    );
  }
}
