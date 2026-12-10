import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/build_hub/build_hub_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/coding/coding_assistant_screen.dart';
import '../../features/create/create_screen.dart';
import '../../features/documents/documents_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/image_gen/image_generator_screen.dart';
import '../../features/projects/projects_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/voice/voice_assistant_screen.dart';
import '../../widgets/app_scaffold.dart';

/// Route paths for NEXORA AI.
///
/// NOTE (Raj's instruction): there is NO login route. No login screen, no
/// email OTP, no sign-in/sign-up, no Supabase Auth gate. The app opens
/// with the Splash screen, then goes directly to [home] as a guest user,
/// with local SQLite guest data only. Supabase is optional cloud storage
/// only, never a login gate.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String create = '/create';
  static const String buildHub = '/build-hub';
  static const String projects = '/projects';
  static const String settings = '/settings';
  static const String imageGenerator = '/image-generator';
  static const String voiceAssistant = '/voice-assistant';
  static const String codingAssistant = '/coding-assistant';
  static const String documents = '/documents';
  static const String search = '/search';
}

/// GoRouter configuration with a bottom-nav shell.
///
/// Bottom nav (per the reference): Home, Chat, central "+" button,
/// Build, Projects. The central "+" opens the Create hub. Feature screens
/// (Image Generator, Voice, Coding, Documents) are full screens pushed
/// on top of the shell so they get their own app bar + back button.
/// Settings likewise.
/// Builds a fresh GoRouter. A factory (not a global singleton) so tests
/// get a clean router per app instance instead of sharing navigation state.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.chat,
              builder: (context, state) => const ChatScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.buildHub,
              builder: (context, state) => const BuildHubScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.projects,
              builder: (context, state) => const ProjectsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.create,
      builder: (context, state) => const CreateScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.imageGenerator,
      builder: (context, state) => const ImageGeneratorScreen(),
    ),
    GoRoute(
      path: AppRoutes.voiceAssistant,
      builder: (context, state) => const VoiceAssistantScreen(),
    ),
    GoRoute(
      path: AppRoutes.codingAssistant,
      builder: (context, state) => const CodingAssistantScreen(),
    ),
    GoRoute(
      path: AppRoutes.documents,
      builder: (context, state) => const DocumentsScreen(),
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => const SearchScreen(),
    ),
  ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('NEXORA AI')),
      body: Center(
        child: Text('Page not found: ${state.uri.path}'),
      ),
    ),
  );
}
