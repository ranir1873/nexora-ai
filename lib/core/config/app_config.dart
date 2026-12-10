/// NEXORA AI — plain (non-secret) app configuration.
///
/// No secrets live here and none are bundled in the app. API keys / tokens
/// (Gemini, Supabase, GitHub) are entered by the user in Settings on their
/// own phone and stored only in local device storage. Nothing here is a
/// login gate: the app is guest-first and works fully offline without keys.
class AppConfig {
  AppConfig._();

  /// Display name shown in the app bar / launcher.
  static const String appName = 'NEXORA AI';

  /// pubspec version, kept in sync by hand with pubspec.yaml.
  static const String appVersion = '1.1.0';
  static const int appVersionCode = 2;

  /// Default backend base URL (Node.js/TypeScript backend in backend/).
  /// Empty means "same-device / not configured yet" — features fall back
  /// to local behaviour. Override in Settings, never hardcode a key here.
  static const String defaultBackendUrl = '';

  /// Default Gemini model name used once a key is configured in Settings.
  static const String defaultGeminiModel = 'gemini-2.5-flash';

  /// Guest data limits (local SQLite only).
  static const int maxGuestChats = 200;
  static const int maxGuestProjects = 100;
}
