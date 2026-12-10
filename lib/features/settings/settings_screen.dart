import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/data/guest_database.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/nexora_logo.dart';

/// Settings screen, per the reference:
/// App Language বাংলা (Bangla), Theme Mode Dark Mode, Notifications
/// Enabled, Privacy & Security, Clear Memory, About NEXORA AI,
/// "NEXORA AI v1.0.0 — Your AI. Your Creativity. Your World."
///
/// There is NO login here: no sign-in, no sign-up, no email OTP, no
/// account of any kind. The guest uses the app as-is; Supabase appears
/// only as an optional cloud-storage toggle (off by default, never a
/// login gate).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _cloudBackupEnabled = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final guest = ref.watch(guestUserProvider);
    final themeLabel = switch (settings.themeMode) {
      ThemeMode.dark => 'Dark Mode',
      ThemeMode.light => 'Light Mode',
      ThemeMode.system => 'System',
    };
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.settings_outlined, color: NexoraColors.brightEmerald),
            SizedBox(width: NexoraSpacing.sm),
            Text('Settings'),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: NexoraSpacing.md),
            child: Center(child: CrownIcon(size: 22)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(NexoraSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              child: Row(
                children: [
                  const NexoraLogoBadge(size: 44),
                  const SizedBox(width: NexoraSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppConfig.appName} v${AppConfig.appVersion}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Your AI. Your Creativity. Your World.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        Text(
                          guest.displayName,
                          style: const TextStyle(
                            color: NexoraColors.brightEmerald,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          _Section(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.language_outlined,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('App Language'),
                trailing: DropdownButton<AppLanguage>(
                  value: settings.language,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final lang in AppLanguage.values)
                      DropdownMenuItem(
                        value: lang,
                        child: Text(lang.label),
                      ),
                  ],
                  onChanged: (lang) {
                    if (lang != null) {
                      ref.read(settingsProvider.notifier).setLanguage(lang);
                    }
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.dark_mode_outlined,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('Theme Mode'),
                trailing: DropdownButton<ThemeMode>(
                  value: settings.themeMode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark Mode'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light Mode'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(settingsProvider.notifier).setThemeMode(mode);
                    }
                  },
                ),
                subtitle: Text('Current: $themeLabel'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_outlined,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('Notifications'),
                subtitle: Text(
                  _notificationsEnabled ? 'Enabled' : 'Disabled',
                ),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                },
              ),
            ],
          ),
          _Section(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.cloud_outlined,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('Supabase cloud backup'),
                subtitle: const Text(
                  'Optional storage only — never required, never a login.',
                ),
                trailing: Switch(
                  value: _cloudBackupEnabled,
                  onChanged: (value) {
                    setState(() => _cloudBackupEnabled = value);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Cloud backup is not set up yet. The app works '
                          'fully offline as a guest.',
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.lock_outline,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('Privacy & Security'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Guest mode: all data stays on this phone. '
                        'No account, no login, nothing is uploaded.',
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('Clear Memory'),
                subtitle: const Text(
                  'Deletes chats, projects and builds stored on this phone.',
                ),
                onTap: () async {
                  await GuestDatabase.clearAll();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Local guest data cleared.'),
                    ),
                  );
                },
              ),
            ],
          ),
          _Section(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: NexoraColors.brightEmerald,
                ),
                title: const Text('About NEXORA AI'),
                subtitle: Text(
                  'Version ${AppConfig.appVersion} '
                  '(${AppConfig.appVersionCode})\n'
                  'Free. No ads. No payments. No login.',
                ),
                isThreeLine: true,
              ),
            ],
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.favorite,
                    color: Color(0xFFEC4899),
                    size: 32,
                  ),
                  const SizedBox(width: NexoraSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NEXORA AI v${AppConfig.appVersion}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Your AI. Your Creativity. Your World.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NexoraSpacing.md),
      child: Card(
        child: Column(children: children),
      ),
    );
  }
}
