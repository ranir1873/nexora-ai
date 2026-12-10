import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/data/guest_database.dart';
import 'core/providers/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// NEXORA AI — Flutter foundation entry point.
///
/// Guest-first, by design (Raj's instruction): NO login screen, NO email
/// OTP, NO sign-in/sign-up, NO Supabase Auth gate. The app opens with the
/// Splash screen, then goes directly to the Home Dashboard. A random local
/// guest id is created once per install and all data lives in local SQLite.
/// Supabase is optional cloud storage only, never a login gate.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final guest = await SettingsNotifier.loadOrCreateGuest(prefs);
  // Create the guest SQLite tables on first launch (chats/projects/builds).
  await GuestDatabase.instance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        guestUserProvider.overrideWithValue(guest),
      ],
      child: const NexoraApp(),
    ),
  );
}

class NexoraApp extends ConsumerStatefulWidget {
  const NexoraApp({super.key});

  @override
  ConsumerState<NexoraApp> createState() => _NexoraAppState();
}

class _NexoraAppState extends ConsumerState<NexoraApp> {
  // One router per app instance, created once (not per build, so theme
  // changes never reset navigation). Tests get a fresh router each time.
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
