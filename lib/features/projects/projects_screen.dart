import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/data/guest_database.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_button.dart';

/// My Projects, per the reference:
/// filters All / Apps / Games / Websites, project rows with Open buttons,
/// "Create New Project" button. Guest-local SQLite data.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  static const List<String> _filters = ['All', 'Apps', 'Games', 'Websites'];

  String _filter = 'All';
  List<Map<String, Object?>> _projects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    await _seedSamplesIfNeeded(db, guest.id);
    final rows = await db.query(
      'projects',
      where: 'guest_id = ?',
      whereArgs: [guest.id],
      orderBy: 'updated_at DESC',
      limit: 100,
    );
    if (!mounted) return;
    setState(() {
      _projects = rows;
      _loading = false;
    });
  }

  /// Seeds the three sample projects from the v2 reference the first time
  /// a guest opens My Projects (Racing Game, Todo App, Portfolio Website),
  /// so the screen matches the design. Only ever seeded once per install.
  Future<void> _seedSamplesIfNeeded(Database db, String guestId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs.getBool('nexora_samples_seeded') == true) return;
    final existing = await db.query(
      'projects',
      where: 'guest_id = ?',
      whereArgs: [guestId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await prefs.setBool('nexora_samples_seeded', true);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    const hour = 3600000;
    const day = 86400000;
    for (final (title, kind, age) in [
      ('Racing Game', 'Game', hour),
      ('Todo App', 'App', 2 * hour),
      ('Portfolio Website', 'Website', day),
    ]) {
      await db.insert('projects', {
        'guest_id': guestId,
        'title': title,
        'kind': kind,
        'data': '{}',
        'created_at': now - age,
        'updated_at': now - age,
      });
    }
    await prefs.setBool('nexora_samples_seeded', true);
  }

  String _relativeTime(int updatedAtMs) {
    final age = DateTime.now().millisecondsSinceEpoch - updatedAtMs;
    const minute = 60000;
    const hour = 3600000;
    const day = 86400000;
    if (age < hour) {
      final m = (age / minute).round().clamp(1, 59);
      return '$m min ago';
    }
    if (age < day) {
      final h = (age / hour).round();
      return '$h hour${h == 1 ? '' : 's'} ago';
    }
    final d = (age / day).round();
    return '$d day${d == 1 ? '' : 's'} ago';
  }

  List<Map<String, Object?>> get _visible {
    if (_filter == 'All') return _projects;
    final wanted = _filter.replaceAll('s', '');
    return _projects
        .where((p) => (p['kind'] as String? ?? '') == wanted)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(NexoraSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Projects',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: NexoraSpacing.sm),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: _filter == filter,
                      onSelected: (_) {
                        setState(() => _filter = filter);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _visible.isEmpty
                    ? const EmptyState(
                        title: 'No projects yet',
                        subtitle:
                            'Things you create with NEXORA AI will be saved here on your phone.',
                        assetPath: 'assets/images/empty_projects.png',
                        icon: Icons.folder_outlined,
                      )
                    : ListView.builder(
                        itemCount: _visible.length,
                        itemBuilder: (context, index) {
                          final project = _visible[index];
                          return Card(
                            child: ListTile(
                              leading: Icon(
                                switch (project['kind'] as String? ?? '') {
                                  'Game' => Icons.sports_esports_outlined,
                                  'Website' => Icons.language_outlined,
                                  _ => Icons.phone_android_outlined,
                                },
                                color: NexoraColors.brightEmerald,
                              ),
                              title: Text(
                                project['title'] as String? ?? 'Untitled',
                              ),
                              subtitle: Text(
                                'Last modified: ${_relativeTime(project['updated_at'] as int? ?? 0)}',
                              ),
                              trailing: FilledButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Opening "${project['title']}" — '
                                        'project viewer is being connected.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Open'),
                              ),
                            ),
                          );
                        },
                      ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          EmeraldGradientButtonFull(
            label: 'Create New Project +',
            icon: Icons.add,
            onPressed: () {
              context.push(AppRoutes.create);
            },
          ),
        ],
      ),
    );
  }
}
