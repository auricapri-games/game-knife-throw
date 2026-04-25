import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import 'ds/app_theme.dart';
import 'l10n/game_strings.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GameKnifeThrowApp());
}

class GameKnifeThrowApp extends StatefulWidget {
  const GameKnifeThrowApp({super.key});

  @override
  State<GameKnifeThrowApp> createState() => _GameKnifeThrowAppState();
}

class _GameKnifeThrowAppState extends State<GameKnifeThrowApp> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await ConsentService.load();
    if (!mounted) return;
    final ctx = _navKey.currentContext;
    if (ctx != null) {
      await ConsentService.ensureConsent(ctx);
    }
  }

  static final GlobalKey<NavigatorState> _navKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameStrings.appTitle,
      debugShowCheckedModeBanner: false,
      navigatorKey: _navKey,
      theme: AppTheme.build(),
      home: const SplashScreen(),
    );
  }
}
