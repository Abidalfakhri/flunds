import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';

import 'ai/app_check_setup.dart';
import 'data/app_settings.dart';
import 'data/auth_service.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initAppCheck();
  await appSettings.load();

  await auth.initialize();
  runApp(const FlundsApp());
}

class FlundsApp extends StatelessWidget {
  const FlundsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeController, appSettings]),
      builder: (context, _) => MaterialApp(
        title: 'Flunds',
        debugShowCheckedModeBanner: false,
        theme: FlundsTheme.light,
        darkTheme: FlundsTheme.dark,
        themeMode: themeController.mode,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final scale = media.textScaler.scale(1) * appSettings.textScale;
          return MediaQuery(
            data: media.copyWith(textScaler: TextScaler.linear(scale)),
            child: _SystemBars(child: child ?? const SizedBox.shrink()),
          );
        },
        supportedLocales: const [
          Locale('id', 'ID'),
          Locale('en', 'US'),
        ],
        locale: const Locale('id', 'ID'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AuthGate(),
      ),
    );
  }
}

class _SystemBars extends StatelessWidget {
  final Widget child;

  const _SystemBars({required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final iconBrightness = dark ? Brightness.light : Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: context.pal.surface,
        systemNavigationBarIconBrightness: iconBrightness,
      ),
      child: child,
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) =>
          auth.isSignedIn ? const AppShell() : const LoginScreen(),
    );
  }
}
