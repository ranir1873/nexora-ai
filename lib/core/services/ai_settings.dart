import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/providers.dart';

/// API keys / tokens the user enters once in Settings on their own phone.
///
/// Stored ONLY in local SharedPreferences on the device. Nothing here is
/// ever hardcoded, bundled in the app, logged or uploaded. The app needs
/// the user's own free Gemini key (Google AI Studio) for real AI answers;
/// without it the features show an honest Bengali setup message instead
/// of any fake answer. GitHub token/username are only for Build Hub's
/// optional "push to GitHub" step — code generation + ZIP export work
/// without them.
class AiSettings {
  const AiSettings({
    this.geminiApiKey = '',
    this.backendUrl = '',
    this.githubToken = '',
    this.githubUsername = '',
  });

  final String geminiApiKey;
  final String backendUrl;
  final String githubToken;
  final String githubUsername;

  bool get hasGeminiKey => geminiApiKey.trim().isNotEmpty;
  bool get hasBackendUrl => backendUrl.trim().isNotEmpty;

  /// Both parts are needed before Build Hub can push to GitHub.
  bool get hasGithub =>
      githubToken.trim().isNotEmpty &&
      githubUsername.trim().isNotEmpty;

  AiSettings copyWith({
    String? geminiApiKey,
    String? backendUrl,
    String? githubToken,
    String? githubUsername,
  }) {
    return AiSettings(
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      backendUrl: backendUrl ?? this.backendUrl,
      githubToken: githubToken ?? this.githubToken,
      githubUsername: githubUsername ?? this.githubUsername,
    );
  }
}

class AiSettingsNotifier extends StateNotifier<AiSettings> {
  AiSettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const String _geminiKey = 'nexora_gemini_api_key';
  static const String _backendUrlKey = 'nexora_backend_url';
  static const String _githubTokenKey = 'nexora_github_token';
  static const String _githubUsernameKey = 'nexora_github_username';

  static AiSettings _load(SharedPreferences prefs) {
    return AiSettings(
      geminiApiKey: prefs.getString(_geminiKey) ?? '',
      backendUrl: prefs.getString(_backendUrlKey) ?? '',
      githubToken: prefs.getString(_githubTokenKey) ?? '',
      githubUsername: prefs.getString(_githubUsernameKey) ?? '',
    );
  }

  Future<void> save(AiSettings settings) async {
    await _prefs.setString(_geminiKey, settings.geminiApiKey.trim());
    await _prefs.setString(_backendUrlKey, settings.backendUrl.trim());
    await _prefs.setString(_githubTokenKey, settings.githubToken.trim());
    await _prefs.setString(
      _githubUsernameKey,
      settings.githubUsername.trim(),
    );
    state = settings.copyWith(
      geminiApiKey: settings.geminiApiKey.trim(),
      backendUrl: settings.backendUrl.trim(),
      githubToken: settings.githubToken.trim(),
      githubUsername: settings.githubUsername.trim(),
    );
  }

  Future<void> clearGeminiKey() async {
    await _prefs.remove(_geminiKey);
    state = state.copyWith(geminiApiKey: '');
  }

  Future<void> clearGithub() async {
    await _prefs.remove(_githubTokenKey);
    await _prefs.remove(_githubUsernameKey);
    state = state.copyWith(githubToken: '', githubUsername: '');
  }
}

/// Current AI settings (Gemini key, backend URL, GitHub token/username).
final aiSettingsProvider =
    StateNotifierProvider<AiSettingsNotifier, AiSettings>((ref) {
  return AiSettingsNotifier(ref.watch(sharedPreferencesProvider));
});
