import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/nexora_logo.dart';

/// Home Dashboard — the FIRST screen after Splash, per the reference:
/// "Welcome to NEXORA AI", 2-column feature cards, then the
/// "NEXORA AI Ultimate" checklist panel. Guest-first: no login.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guest = ref.watch(guestUserProvider);
    final language = ref.watch(appLanguageProvider);
    final welcome = switch (language) {
      AppLanguage.bengali => 'NEXORA AI-তে স্বাগতম',
      AppLanguage.hindi => 'NEXORA AI में स्वागत है',
      AppLanguage.english => 'Welcome to NEXORA AI',
    };
    return ListView(
      padding: const EdgeInsets.all(NexoraSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(NexoraSpacing.md),
            child: Row(
              children: [
                const RobotAvatar(size: 84),
                const SizedBox(width: NexoraSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        welcome,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: NexoraSpacing.xs),
                      Text(
                        'Your AI. Your Creativity. Your World.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: NexoraSpacing.xs),
                      Text(
                        guest.displayName,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: NexoraColors.brightEmerald),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: NexoraSpacing.md),
        _FeatureGrid(
          items: [
            _FeatureItem(
              title: 'AI Chat',
              subtitle: 'Smart Chat',
              icon: Icons.chat_bubble_outline,
              onTap: () => context.go(AppRoutes.chat),
            ),
            _FeatureItem(
              title: 'AI Image',
              subtitle: 'Create Images',
              icon: Icons.image_outlined,
              onTap: () => context.push(AppRoutes.imageGenerator),
            ),
            _FeatureItem(
              title: 'AI Voice',
              subtitle: 'Talk & Listen',
              icon: Icons.mic_outlined,
              onTap: () => context.push(AppRoutes.voiceAssistant),
            ),
            _FeatureItem(
              title: 'AI Search',
              subtitle: 'Find Anything',
              icon: Icons.search_outlined,
              onTap: () => context.push(AppRoutes.search),
            ),
            _FeatureItem(
              title: 'AI Coding',
              subtitle: 'Write Code',
              icon: Icons.code_outlined,
              onTap: () => context.push(AppRoutes.codingAssistant),
            ),
            _FeatureItem(
              title: 'Build Hub',
              subtitle: 'Create Apps',
              icon: Icons.build_outlined,
              onTap: () => context.go(AppRoutes.buildHub),
            ),
            _FeatureItem(
              title: 'Documents',
              subtitle: 'Analyze Files',
              icon: Icons.description_outlined,
              onTap: () => context.push(AppRoutes.documents),
            ),
            _FeatureItem(
              title: 'My Projects',
              subtitle: 'Your Work',
              icon: Icons.folder_outlined,
              onTap: () => context.go(AppRoutes.projects),
            ),
          ],
        ),
        const SizedBox(height: NexoraSpacing.md),
        const _UltimateChecklist(),
      ],
    );
  }
}

class _FeatureItem {
  const _FeatureItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.items});

  final List<_FeatureItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: NexoraSpacing.md,
        crossAxisSpacing: NexoraSpacing.md,
        childAspectRatio: 1.5,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: item.onTap,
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
                      boxShadow: AppTheme.glowShadow(blur: 12, opacity: 0.3),
                    ),
                    child: Icon(item.icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: NexoraSpacing.sm),
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    item.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "NEXORA AI Ultimate" checklist panel from the reference.
class _UltimateChecklist extends StatelessWidget {
  const _UltimateChecklist();

  static const List<String> _points = [
    'No Login Required',
    '100% Free Forever',
    'No Ads',
    'Premium UI',
    'Multi-Language (Bangla / Hindi / English)',
    'Powered by AI',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NexoraSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const NexoraLogoBadge(size: 28),
                const SizedBox(width: NexoraSpacing.sm),
                Text(
                  'NEXORA AI Ultimate',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: NexoraColors.brightEmerald,
                      ),
                ),
              ],
            ),
            const SizedBox(height: NexoraSpacing.sm),
            for (final point in _points)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: NexoraColors.brightEmerald,
                      size: 20,
                    ),
                    const SizedBox(width: NexoraSpacing.sm),
                    Expanded(
                      child: Text(
                        point,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
