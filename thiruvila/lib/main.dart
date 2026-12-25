import 'package:flutter/material.dart';

import 'data/local_database.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = LocalDatabase();
  await db.init();
  final appState = AppState(db)..loadSession();
  runApp(ThiruvilaApp(appState: appState));
}

class ThiruvilaApp extends StatelessWidget {
  final AppState appState;
  const ThiruvilaApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'THIRUVILA – Festival & Function Planner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: appState.isLoggedIn
              ? AppShell(appState: appState)
              : AuthScreen(appState: appState),
        );
      },
    );
  }
}
