import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/data/guest_database.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/services/ai_settings.dart';
import '../../core/services/app_builder.dart';
import '../../core/services/gemini_client.dart';
import '../../core/services/github_service.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_button.dart';

/// Build Hub, per the reference:
/// "Create Your Own App, Game or Website with AI Power",
/// tiles Build App / Game / Website / Utility, "Start Building" button,
/// then the guest's local build-job history.
///
/// v1.2: describing an app sends the idea to real Gemini
/// (gemini-2.5-flash), which returns a COMPLETE small Flutter/website
/// project — file list + code viewer + ZIP export, all on the phone.
/// "Push to GitHub" (needs the GitHub token + username in Settings)
/// creates the repo, uploads the files and triggers the GitHub Actions
/// APK workflow. The phone never compiles an APK — that is stated
/// honestly in the UI. With no Gemini key the screen shows the Bengali
/// setup message instead of a fake build.
class BuildHubScreen extends ConsumerStatefulWidget {
  const BuildHubScreen({super.key});

  @override
  ConsumerState<BuildHubScreen> createState() => _BuildHubScreenState();
}

class _BuildHubScreenState extends ConsumerState<BuildHubScreen> {
  List<Map<String, Object?>> _jobs = [];
  bool _loading = true;

  GeneratedProject? _project;
  bool _generating = false;
  bool _pushing = false;
  String? _notice;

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

  Future<void> _recordJob(String name, String status) async {
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    await db.insert('build_jobs', {
      'guest_id': guest.id,
      'name': name,
      'status': status,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await _loadJobs();
  }

  Future<void> _openDescribe(String kind) async {
    final controller = TextEditingController();
    final description = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$kind বানাও'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'তোমার অ্যাপটা কেমন হবে লেখো…\n'
                'যেমন: "একটা সহজ টু-ডু অ্যাপ, কাজ যোগ করা আর মুছা যাবে"',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('বানাও'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (description == null || description.isEmpty || !mounted) return;
    await _generate(kind, description);
  }

  Future<void> _generate(String kind, String description) async {
    final aiSettings = ref.read(aiSettingsProvider);
    if (!aiSettings.hasGeminiKey) {
      setState(() {
        _notice = kGeminiKeyNeededMessage;
        _project = null;
      });
      return;
    }
    setState(() {
      _generating = true;
      _notice = null;
      _project = null;
    });
    try {
      final client = GeminiClient(apiKey: aiSettings.geminiApiKey);
      final project = await generateProject(
        client: client,
        kind: kind,
        description: description,
      );
      if (!mounted) return;
      setState(() {
        _project = project;
        _generating = false;
        _notice = 'তৈরি! নিচে ফাইলগুলো দেখো — ZIP ডাউনলোড করো বা GitHub-এ push করো।';
      });
      await _recordJob(project.appName, 'generated');
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _generating = false;
        _notice = '⚠️ ${e.userMessage}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generating = false;
        _notice = '⚠️ কিছু একটা ভুল হয়েছে — আবার চেষ্টা করো।';
      });
    }
  }

  Future<void> _downloadZip() async {
    final project = _project;
    if (project == null) return;
    final bytes = buildProjectZip(project);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${project.repoSlug}.zip');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'My app "${project.appName}" — built with NEXORA AI',
      subject: '${project.appName} project ZIP',
    );
  }

  Future<void> _pushToGithub() async {
    final project = _project;
    if (project == null || _pushing) return;
    final aiSettings = ref.read(aiSettingsProvider);
    if (!aiSettings.hasGithub) {
      setState(() => _notice = kGithubNeededMessage);
      return;
    }
    setState(() {
      _pushing = true;
      _notice = null;
    });
    try {
      final service = GitHubService(token: aiSettings.githubToken);
      final owner = aiSettings.githubUsername;
      final repoUrl = await service.createRepo(
        project.repoSlug,
        '${project.appName} — built with NEXORA AI. ${project.description}',
      );
      for (final file in project.files) {
        await service.uploadFile(
          owner: owner,
          repo: project.repoSlug,
          path: file.path,
          content: file.content,
          message: 'Add ${file.path} (NEXORA AI)',
        );
      }
      await service.uploadFile(
        owner: owner,
        repo: project.repoSlug,
        path: '.github/workflows/build-apk.yml',
        content: kGeneratedApkWorkflow,
        message: 'Add GitHub Actions APK workflow (NEXORA AI)',
      );
      await service.dispatchApkWorkflow(owner: owner, repo: project.repoSlug);
      if (!mounted) return;
      setState(() {
        _pushing = false;
        _notice =
            '✅ GitHub-এ push হয়েছে!\n$repoUrl\n\nGitHub Actions এখন APK বানাচ্ছে — রিপোর Actions ট্যাবে দেখো (কয়েক মিনিট লাগে)। APK তৈরি হলে সেখান থেকে ডাউনলোড করা যাবে।';
      });
      await _recordJob(project.appName, 'pushed to GitHub');
    } on GitHubException catch (e) {
      if (!mounted) return;
      setState(() {
        _pushing = false;
        _notice = '⚠️ ${e.userMessage}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pushing = false;
        _notice = '⚠️ GitHub-এ push করা যায়নি — আবার চেষ্টা করো।';
      });
    }
  }

  Future<void> _showFile(GeneratedFile file) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(file.path),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              file.content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: file.content));
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('কোড কপি হয়েছে।')),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('বন্ধ করো'),
          ),
        ],
      ),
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
                const SizedBox(height: NexoraSpacing.xs),
                const Text(
                  'APK ফোনে বানানো যায় না — কোড বানিয়ে GitHub-এ push '
                  'করলে GitHub Actions APK বানিয়ে দেবে।',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: NexoraSpacing.md),
        _buildRow(
          icon: Icons.phone_android_outlined,
          label: 'Create App',
          onTap: () => _openDescribe('App'),
        ),
        _buildRow(
          icon: Icons.sports_esports_outlined,
          label: 'Create Game',
          onTap: () => _openDescribe('Game'),
        ),
        _buildRow(
          icon: Icons.language_outlined,
          label: 'Create Website',
          onTap: () => _openDescribe('Website'),
        ),
        _buildRow(
          icon: Icons.dashboard_customize_outlined,
          label: 'Custom Project',
          onTap: () => _openDescribe('Custom Project'),
        ),
        const SizedBox(height: NexoraSpacing.md),
        EmeraldGradientButtonFull(
          label: 'Start Building',
          icon: Icons.rocket_launch_outlined,
          isLoading: _generating,
          onPressed: () => _openDescribe('App'),
        ),
        if (_notice != null) ...[
          const SizedBox(height: NexoraSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_notice!),
                  if (_notice == kGeminiKeyNeededMessage ||
                      _notice == kGithubNeededMessage) ...[
                    const SizedBox(height: NexoraSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.settings),
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      label: const Text('Settings খুলুন'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (_project != null) ...[
          const SizedBox(height: NexoraSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _project!.appName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  if (_project!.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(_project!.description),
                  ],
                  const SizedBox(height: NexoraSpacing.md),
                  Text(
                    'Files (${_project!.files.length}) — দেখতে ট্যাপ করো',
                    style: const TextStyle(
                      color: NexoraColors.brightEmerald,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: NexoraSpacing.sm),
                  for (final file in _project!.files)
                    ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.description_outlined,
                        color: NexoraColors.brightEmerald,
                      ),
                      title: Text(
                        file.path,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 18),
                      onTap: () => _showFile(file),
                    ),
                  const SizedBox(height: NexoraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _downloadZip,
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Download ZIP'),
                        ),
                      ),
                      const SizedBox(width: NexoraSpacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _pushing ? null : _pushToGithub,
                          icon: _pushing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.cloud_upload_outlined,
                                  size: 18),
                          label: Text(
                            _pushing ? 'Push হচ্ছে…' : 'Push to GitHub',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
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
