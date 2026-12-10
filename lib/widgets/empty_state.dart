import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Standard empty state used by Chat, Projects and other list screens.
///
/// [assetPath] is optional: when given, the image is shown if the asset
/// exists; if it fails to load (missing asset, bad path) a Material icon
/// is shown instead — the screen never crashes on a missing asset.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.assetPath,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? assetPath;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NexoraSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (assetPath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                child: Image.asset(
                  assetPath!,
                  width: 220,
                  height: 165,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallbackIcon(colorScheme),
                ),
              )
            else
              _fallbackIcon(colorScheme),
            const SizedBox(height: NexoraSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: NexoraSpacing.sm),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.65),
                    ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: NexoraSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon(ColorScheme colorScheme) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: NexoraColors.emeraldTint,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Icon(icon, size: 48, color: NexoraColors.emerald),
    );
  }
}
