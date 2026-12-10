import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// AI Search, per the v2 reference:
/// search box "Search anything..."; tabs Web (selected) / News / Videos /
/// More; a code snippet result with line numbers; a "Top 10 AI Tools"
/// result; "Explain Code" button; "✓ Code is correct!"; Copy / Run buttons.
///
/// Foundation version: searching runs a local sample-result flow
/// (real web search is wired by the search feature agent — see TODO).
/// Copy works for real; Explain Code shows a local explanation.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const List<String> _tabs = ['Web', 'News', 'Videos', 'More'];
  static const String _sampleCode = '''void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXORA AI',
      home: Scaffold(
        appBar: AppBar(title: const Text('Hello')),
        body: const Center(child: Text('Welcome')),
      ),
    );
  }
}''';

  final TextEditingController _queryController = TextEditingController();
  String _tab = 'Web';
  bool _searched = false;
  bool _explained = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _search() {
    if (_queryController.text.trim().isEmpty) return;
    // TODO(search agent): call the real search backend here. Until then,
    // show the sample results below (code snippet + Top 10 AI Tools).
    setState(() {
      _searched = true;
      _explained = false;
    });
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(const ClipboardData(text: _sampleCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Code copied to clipboard.')),
    );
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
          else ...[
            _CodeResultCard(
              code: _sampleCode,
              onCopy: _copyCode,
              onRun: () => context.push(AppRoutes.codingAssistant),
            ),
            const SizedBox(height: NexoraSpacing.md),
            Card(
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: NexoraGradients.emerald,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.article_outlined,
                      color: Colors.white),
                ),
                title: const Text(
                  'Top 10 AI Tools',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Boost Your Productivity\nhttps://techcrunch.com',
                ),
                isThreeLine: true,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening the article in the browser…'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: NexoraSpacing.md),
            EmeraldGradientButtonFull(
              label: 'Explain Code',
              icon: Icons.psychology_outlined,
              onPressed: () {
                setState(() => _explained = true);
              },
            ),
            if (_explained) ...[
              const SizedBox(height: NexoraSpacing.md),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(NexoraSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: NexoraColors.brightEmerald,
                          ),
                          SizedBox(width: NexoraSpacing.sm),
                          Text(
                            'Code is correct!',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      SizedBox(height: NexoraSpacing.sm),
                      Text(
                        'main() starts the app with runApp, which builds '
                        'MyApp — a StatelessWidget that returns a '
                        'MaterialApp with a home screen showing "Welcome".',
                      ),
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

/// Code snippet result card with line numbers, Copy / Run buttons.
class _CodeResultCard extends StatelessWidget {
  const _CodeResultCard({
    required this.code,
    required this.onCopy,
    required this.onRun,
  });

  final String code;
  final VoidCallback onCopy;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final lines = code.split('\n');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NexoraSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dart · main.dart',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: NexoraColors.brightEmerald,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: NexoraColors.brightEmerald,
                      size: 18,
                    ),
                    SizedBox(width: 4),
                    Text('Code is correct!'),
                  ],
                ),
              ],
            ),
            const Divider(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 1; i <= lines.length; i++)
                        Text(
                          '$i',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: Colors.white54,
                            height: 1.5,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: NexoraSpacing.md),
                  SelectableText(
                    code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: NexoraSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: NexoraSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRun,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Run'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
