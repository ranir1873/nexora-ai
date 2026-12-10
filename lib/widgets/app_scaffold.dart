import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/providers.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import 'nexora_logo.dart';

/// Root shell for the bottom-nav tabs, per the reference design:
/// Home, Chat, central "+" button, Build, Projects.
///
/// The central "+" is a floating action button docked in a notched
/// BottomAppBar; it opens the Create hub (/create). Settings is reached
/// from the profile icon in the app bar — there is no login screen
/// anywhere in the app.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<_Tab> _tabs = <_Tab>[
    _Tab(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      route: AppRoutes.home,
    ),
    _Tab(
      label: 'Chat',
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      route: AppRoutes.chat,
    ),
    _Tab(
      label: 'Build',
      icon: Icons.build_outlined,
      selectedIcon: Icons.build,
      route: AppRoutes.buildHub,
    ),
    _Tab(
      label: 'Projects',
      icon: Icons.folder_outlined,
      selectedIcon: Icons.folder,
      route: AppRoutes.projects,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guest = ref.watch(guestUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            NexoraLogoBadge(size: 32),
            SizedBox(width: NexoraSpacing.sm),
            Text('NEXORA AI'),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Center(child: CrownIcon(size: 22)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push(AppRoutes.settings),
          ),
          Padding(
            padding: const EdgeInsets.only(right: NexoraSpacing.sm),
            child: Tooltip(
              message: guest.displayName,
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: NexoraColors.emerald,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.create),
        tooltip: 'Create',
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: EdgeInsets.zero,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < 2; i++) _navItem(context, i),
            const SizedBox(width: 56),
            for (var i = 2; i < 4; i++) _navItem(context, i),
          ],
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, int tabIndex) {
    final tab = _tabs[tabIndex];
    final selected = navigationShell.currentIndex == tabIndex;
    final color = selected
        ? NexoraColors.brightEmerald
        : Theme.of(context).brightness == Brightness.dark
            ? Colors.white60
            : Colors.black54;
    return Expanded(
      child: InkWell(
        onTap: () => navigationShell.goBranch(tabIndex),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? tab.selectedIcon : tab.icon, color: color),
              const SizedBox(height: 2),
              Text(
                tab.label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
}
