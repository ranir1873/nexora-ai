import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// Loading / Splash screen, per the v2 reference:
/// glowing emerald "N" logo, "NEXORA AI",
/// "Your AI. Your Creativity. Your World.", robot head,
/// Earth/globe at the bottom, checklist with green ticks
/// (AI Chat, Image Generator, Voice Assistant, Code & Build Apps,
/// Much More...), and a "Powered by Advanced AI" pill at the bottom.
/// Dark navy background with emerald glow. No login — after a short
/// beat (or a tap) it goes straight to the Home Dashboard as a guest.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), _goHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexoraColors.deepNavy,
      body: SafeArea(
        child: GestureDetector(
          onTap: _goHome,
          behavior: HitTestBehavior.opaque,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(NexoraSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: NexoraSpacing.sm),
                const NexoraLogo(size: 110),
                const SizedBox(height: NexoraSpacing.md),
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                    children: [
                      TextSpan(
                        text: 'NEXORA ',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'AI',
                        style: TextStyle(color: NexoraColors.brightEmerald),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: NexoraSpacing.sm),
                const Text(
                  'Your AI. Your Creativity. Your World.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: NexoraSpacing.lg),
                const RobotAvatar(size: 110),
                const SizedBox(height: NexoraSpacing.md),
                const _Checklist(),
                const SizedBox(height: NexoraSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NexoraSpacing.md,
                    vertical: NexoraSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: NexoraColors.brightEmerald.withValues(alpha: 0.6),
                    ),
                    color: NexoraColors.emerald.withValues(alpha: 0.25),
                    boxShadow: AppTheme.glowShadow(blur: 16, opacity: 0.3),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt,
                        color: NexoraColors.neonEmerald,
                        size: 18,
                      ),
                      SizedBox(width: NexoraSpacing.sm),
                      Text(
                        'Powered by Advanced AI',
                        style: TextStyle(
                          color: NexoraColors.neonEmerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: NexoraSpacing.lg),
                EmeraldGradientButtonFull(
                  label: 'Get Started',
                  icon: Icons.arrow_forward,
                  onPressed: _goHome,
                ),
                const SizedBox(height: NexoraSpacing.sm),
                const Text(
                  'Free forever · No ads · No login required',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: NexoraSpacing.md),
                const GlobeArt(height: 110),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// v2 checklist: green tick squares + labels.
class _Checklist extends StatelessWidget {
  const _Checklist();

  static const List<String> _items = [
    'AI Chat',
    'Image Generator',
    'Voice Assistant',
    'Code & Build Apps',
    'Much More...',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in _items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    gradient: NexoraGradients.emerald,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: NexoraSpacing.md),
                Text(
                  item,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
