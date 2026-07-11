import 'package:flutter/material.dart';

import 'app/app_scope.dart';
import 'app/app_state.dart';
import 'screens/challenge_screen.dart';
import 'screens/collection_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final appState = AppState(
    storage: storage,
    progress: storage.loadProgress(),
    settings: storage.loadSettings(),
  );
  runApp(ArrowTraceApp(appState: appState));
}

class ArrowTraceApp extends StatelessWidget {
  const ArrowTraceApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: appState,
      // Rebuild MaterialApp when settings change so dark mode flips live.
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'Arrow Trace',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: appState.settings.darkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            initialRoute: '/',
            routes: {
              '/': (_) => const HomeScreen(),
              '/challenge': (_) => const ChallengeScreen(),
              '/collection': (_) => const CollectionScreen(),
              '/settings': (_) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
