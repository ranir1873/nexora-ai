import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported app languages: Bengali, Hindi, English.
enum AppLanguage {
  bengali('bn', 'বাংলা'),
  hindi('hi', 'हिन्दी'),
  english('en', 'English');

  const AppLanguage(this.code, this.label);
  final String code;
  final String label;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.bengali,
    );
  }
}

/// Guest identity.
///
/// NEXORA AI has NO login: there is no account, no email, no OTP and no
/// Supabase Auth gate. Every install gets a random local guest id, stored
/// only on the device, used to scope local SQLite data. Nothing about the
/// guest ever leaves the phone unless the user explicitly enables optional
/// cloud sync in Settings.
class GuestUser {
  const GuestUser({required this.id, required this.createdAt});

  final String id;
  final DateTime createdAt;

  String get displayName => 'Guest ${id.substring(0, 6).toUpperCase()}';
}

/// Persisted app settings (theme + language), loaded once in main().
class AppSettings {
  const AppSettings({
    // Dark is the default look per Raj's final UI reference (deep navy).
    this.themeMode = ThemeMode.dark,
    this.language = AppLanguage.bengali,
  });

  final ThemeMode themeMode;
  final AppLanguage language;

  AppSettings copyWith({ThemeMode? themeMode, AppLanguage? language}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const String _themeKey = 'nexora_theme_mode';
  static const String _languageKey = 'nexora_language';
  static const String _guestIdKey = 'nexora_guest_id';
  static const String _guestCreatedKey = 'nexora_guest_created_at';

  static AppSettings _load(SharedPreferences prefs) {
    final themeRaw = prefs.getString(_themeKey);
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeRaw,
      // No saved preference yet -> dark (the reference design's look).
      orElse: () => ThemeMode.dark,
    );
    return AppSettings(
      themeMode: themeMode,
      language: AppLanguage.fromCode(prefs.getString(_languageKey)),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _prefs.setString(_languageKey, language.code);
    state = state.copyWith(language: language);
  }

  /// Returns the existing guest id, or creates + persists a new one.
  /// Called once at startup; never requires any user input.
  static Future<GuestUser> loadOrCreateGuest(SharedPreferences prefs) async {
    var id = prefs.getString(_guestIdKey);
    var createdRaw = prefs.getString(_guestCreatedKey);
    if (id == null || id.isEmpty) {
      final rand = Random.secure();
      final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
      final salt = List.generate(
        6,
        (_) => rand.nextInt(36).toRadixString(36),
      ).join();
      id = 'g$stamp$salt';
      final now = DateTime.now();
      await prefs.setString(_guestIdKey, id);
      await prefs.setString(_guestCreatedKey, now.toIso8601String());
      return GuestUser(id: id, createdAt: now);
    }
    final created = createdRaw == null
        ? DateTime.now()
        : DateTime.tryParse(createdRaw) ?? DateTime.now();
    return GuestUser(id: id, createdAt: created);
  }
}

/// SharedPreferences instance, initialised in main() before runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialised in main()');
});

/// Current settings (theme mode + language).
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(sharedPreferencesProvider));
});

/// The local guest user. No login, no account — just a device-local id.
final guestUserProvider = Provider<GuestUser>((ref) {
  throw UnimplementedError('Guest user must be initialised in main()');
});

/// Convenience: current theme mode.
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});

/// Convenience: current app language.
final appLanguageProvider = Provider<AppLanguage>((ref) {
  return ref.watch(settingsProvider).language;
});
