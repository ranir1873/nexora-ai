import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/guest_database.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_button.dart';

/// Build Hub, per the reference:
/// "Create Your Own App, Game or Website with AI Power",
/// tiles Build App / Game / Website / Utility, "Start Building" button,
/// then the guest's local build-job history.
class BuildHubScreen extends ConsumerStatefulWidget {
  const BuildHubScreen({super.key});

  @override
  ConsumerState<BuildHubScreen> createState() => _BuildHubScreenState();
}

class _BuildHubScreenState extends ConsumerState<BuildHubScreen> {
  List<Map<String, Object?>> _jobs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    final rows = await db.query(
      'build_jobs',
      where: 'guest_id = ?',
      whereArgs: [guest.id],
      orderBy: 'created_at DESC',
      limit: 50,
    );
    if (!mounted) return;
    setState(() {
      _jobs = rows;
      _loading = false;
    });
  }

  Future<void> _startBuilding(String kind) async {
    // TODO(build agent): open the real "describe your app" flow and submit
    // it to the backend / GitHub build pipeline. For now record the
    // request locally so the flow is demonstrable end-to-end.
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    await db.insert('build_jobs', {
      'guest_id': guest.id,
      'name': 'My $kind ${_jobs.length + 1}',
      'status': 'queued',
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await _loadJobs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$kind build request saved locally.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(NexoraSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(NexoraSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/build_hub.png',
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.build_outlined,
                      size: 72,
                      color: NexoraColors.brightEmerald,
                    ),
                  ),
                ),
                const SizedBox(height: NexoraSpacing.md),
                Text(
                  'Build Hub',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: NexoraSpacing.xs),
                Text(
                  'Create Your Own App, Game or Website with AI Power',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: NexoraSpacing.md),
        _buildRow(
          icon: Icons.phone_android_outlined,
          label: 'Create App',
          onTap: () => _startBuilding('App'),
        ),
        _buildRow(
          icon: Icons.sports_esports_outlined,
          label: 'Create Game',
          onTap: () => _startBuilding('Game'),
        ),
        _buildRow(
          icon: Icons.language_outlined,
          label: 'Create Website',
          onTap: () => _startBuilding('Website'),
        ),
        _buildRow(
          icon: Icons.dashboard_customize_outlined,
          label: 'Custom Project',
          onTap: () => _startBuilding('Custom Project'),
        ),
        const SizedBox(height: NexoraSpacing.md),
        EmeraldGradientButtonFull(
          label: 'Start Building',
          icon: Icons.rocket_launch_outlined,
          onPressed: () => _startBuilding('App'),
        ),
        const SizedBox(height: NexoraSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your builds',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.projects),
              child: const Text('View projects'),
            ),
          ],
        ),
        const SizedBox(height: NexoraSpacing.sm),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_jobs.isEmpty)
          const EmptyState(
            title: 'No builds yet',
            subtitle: 'Your app builds will appear here.',
            assetPath: 'assets/images/empty_projects.png',
            icon: Icons.build_outlined,
          )
        else
          ..._jobs.map(
            (job) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.phone_android_outlined,
                  color: NexoraColors.brightEmerald,
                ),
                title: Text(job['name'] as String? ?? 'Untitled app'),
                subtitle: Text('Status: ${job['status'] as String? ?? '-'}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NexoraSpacing.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: NexoraGradients.emerald,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
