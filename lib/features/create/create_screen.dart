import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';

/// Create hub — opened from the central "+" button in the bottom nav.
/// Every card navigates to its real feature screen.
class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final options = <_CreateOption>[
      _CreateOption(
        title: 'AI Chat',
        subtitle: 'Ask anything',
        icon: Icons.chat_bubble_outline,
        route: AppRoutes.chat,
        isTab: true,
      ),
      _CreateOption(
        title: 'Image Generator',
        subtitle: 'AI images from text',
        icon: Icons.image_outlined,
        route: AppRoutes.imageGenerator,
      ),
      _CreateOption(
        title: 'Website Builder',
        subtitle: 'Build a website',
        icon: Icons.language_outlined,
        route: AppRoutes.buildHub,
        isTab: true,
      ),
      _CreateOption(
        title: 'App Builder',
        subtitle: 'Build an app',
        icon: Icons.phone_android_outlined,
        route: AppRoutes.buildHub,
        isTab: true,
      ),
      _CreateOption(
        title: 'Game Builder',
        subtitle: 'Build a game',
        icon: Icons.sports_esports_outlined,
        route: AppRoutes.buildHub,
        isTab: true,
      ),
      _CreateOption(
        title: 'Coding Assistant',
        subtitle: 'Write & explain code',
        icon: Icons.code_outlined,
        route: AppRoutes.codingAssistant,
      ),
      _CreateOption(
        title: 'Document Assistant',
        subtitle: 'Summarise & draft docs',
        icon: Icons.description_outlined,
        route: AppRoutes.documents,
      ),
      _CreateOption(
        title: 'Voice Assistant',
        subtitle: 'Talk to NEXORA',
        icon: Icons.mic_outlined,
        route: AppRoutes.voiceAssistant,
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Create')),
      body: ListView(
        padding: const EdgeInsets.all(NexoraSpacing.md),
        children: [
          Text(
            'What do you want to create?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: NexoraSpacing.xs),
          Text(
            'Pick something — free, no login needed.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: NexoraSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: NexoraSpacing.md,
              crossAxisSpacing: NexoraSpacing.md,
              childAspectRatio: 1.25,
            ),
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    if (option.isTab) {
                      context.go(option.route);
                    } else {
                      context.push(option.route);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(NexoraSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: NexoraGradients.emerald,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            option.icon,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: NexoraSpacing.sm),
                        Text(
                          option.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          option.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CreateOption {
  const _CreateOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.isTab = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  /// True when the target is a bottom-nav tab (use go, not push).
  final bool isTab;
}
