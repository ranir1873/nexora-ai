import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/router/app_router.dart';
import '../../core/services/ai_settings.dart';
import '../../core/services/gemini_client.dart';
import '../../core/services/web_search_service.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// AI Search, per the v2 reference:
/// search box "Search anything..."; tabs Web (selected) / News / Videos /
/// More; result cards; an "Explain" action.
///
/// v1.2: searching calls the real web (DuckDuckGo, free, no key) and
/// shows real result titles, snippets and links — tapping a result
/// opens it in the browser. "AI দিয়ে বুঝিয়ে দাও" explains the results
/// with real Gemini (needs the key in Settings; otherwise it says so
/// honestly). No sample/fake results anywhere.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const List<String> _tabs = ['Web', 'News', 'Videos', 'More'];

  final TextEditingController _queryController = TextEditingController();
  final WebSearchService _searchService = WebSearchService();
  String _tab = 'Web';
  bool _searching = false;
  bool _searched = false;
  List<WebSearchResult> _results = [];
  String? _errorMessage;
  String? _explanation;
  bool _explaining = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _queryController.text.trim();
    if (query.isEmpty || _searching) return;
    if (_tab != 'Web') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'News / Videos / More সার্চ এখনো যোগ হয়নি — Web সার্চ ব্যবহার করো।',
          ),
        ),
      );
      return;
    }
    setState(() {
      _searching = true;
      _searched = true;
      _errorMessage = null;
      _explanation = null;
      _results = [];
    });
    try {
      final results = await _searchService.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    } on WebSearchException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '⚠️ ${e.userMessage}';
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '⚠️ সার্চ করা যাচ্ছে না — আবার চেষ্টা করো।';
        _searching = false;
      });
    }
  }

  Future<void> _openResult(WebSearchResult result) async {
    final uri = Uri.tryParse(result.url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: result.url));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ব্রাউজার খোলা যায়নি — লিংক কপি করা হয়েছে।'),
        ),
      );
    }
  }

  Future<void> _explain() async {
    if (_explaining) return;
    final aiSettings = ref.read(aiSettingsProvider);
    if (!aiSettings.hasGeminiKey) {
      setState(() => _explanation = kGeminiKeyNeededMessage);
      return;
    }
    setState(() => _explaining = true);
    try {
      final client = GeminiClient(apiKey: aiSettings.geminiApiKey);
      final contextText = _results
          .take(5)
          .map((r) => '- ${r.title}: ${r.snippet} (${r.url})')
          .join('\n');
      final reply = await client.generateText(
        'Explain this search topic simply, using these web results:\n'
        'Topic: ${_queryController.text.trim()}\n$contextText',
        systemPrompt: kNexoraSystemPrompt,
      );
      if (!mounted) return;
      setState(() {
        _explanation = reply;
        _explaining = false;
      });
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _explanation = '⚠️ ${e.userMessage}';
        _explaining = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _explanation = '⚠️ কিছু একটা ভুল হয়েছে — আবার চেষ্টা করো।';
        _explaining = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Search'),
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
          TextField(
            controller: _queryController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Search anything...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _search,
                tooltip: 'Search',
              ),
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tab in _tabs)
                  Padding(
                    padding: const EdgeInsets.only(right: NexoraSpacing.sm),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: _tab == tab,
                      onSelected: (_) {
                        setState(() => _tab = tab);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          if (!_searched)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(NexoraSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Try searching for:',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: NexoraSpacing.sm),
                    for (final sample in [
                      'Top 10 AI tools',
                      'Flutter hello world',
                      'How to build an app',
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: InkWell(
                          onTap: () {
                            _queryController.text = sample;
                            _search();
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.trending_up,
                                size: 18,
                                color: NexoraColors.brightEmerald,
                              ),
                              const SizedBox(width: NexoraSpacing.sm),
                              Text(sample),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )
          else if (_searching)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(NexoraSpacing.md),
                child: Text(_errorMessage!),
              ),
            )
          else ...[
            for (final result in _results) ...[
              Card(
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: NexoraGradients.emerald,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.language_outlined,
                        color: Colors.white),
                  ),
                  title: Text(
                    result.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${result.snippet}\n${result.url}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _openResult(result),
                ),
              ),
              const SizedBox(height: NexoraSpacing.sm),
            ],
            EmeraldGradientButtonFull(
              label: 'AI দিয়ে বুঝিয়ে দাও',
              icon: Icons.psychology_outlined,
              isLoading: _explaining,
              onPressed: _explain,
            ),
            if (_explanation != null) ...[
              const SizedBox(height: NexoraSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(NexoraSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(_explanation!),
                      if (_explanation == kGeminiKeyNeededMessage) ...[
                        const SizedBox(height: NexoraSpacing.md),
                        OutlinedButton.icon(
                          onPressed: () => context.push(AppRoutes.settings),
                          icon:
                              const Icon(Icons.settings_outlined, size: 18),
                          label: const Text('Settings খুলুন'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
