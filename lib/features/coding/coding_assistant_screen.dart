import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// AI Coding Assistant, per the reference:
/// language tabs Flutter / Python / Web / More, prompt box,
/// "Generate Code" button, code block with Copy Code.
///
/// Foundation version: generates a small template snippet locally for the
/// chosen language; the coding feature agent wires the real code model
/// here (see TODO). Copy Code copies the shown code to the clipboard.
class CodingAssistantScreen extends StatefulWidget {
  const CodingAssistantScreen({super.key});

  @override
  State<CodingAssistantScreen> createState() => _CodingAssistantScreenState();
}

class _CodingAssistantScreenState extends State<CodingAssistantScreen> {
  static const List<String> _languages = ['Flutter', 'Python', 'Web', 'More'];

  String _language = 'Flutter';
  final TextEditingController _promptController = TextEditingController(
    text: 'Create a simple Flutter calculator app',
  );
  bool _isGenerating = false;
  String _code = '';

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  String _localTemplate(String prompt) {
    return switch (_language) {
      'Flutter' => '''
// NEXORA AI — local template for: $prompt
// (Real AI code generation is being connected.)
import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      home: Scaffold(
        appBar: AppBar(title: const Text('Calculator')),
        body: const Center(child: Text('0')),
      ),
    );
  }
}
''',
      'Python' => '''
# NEXORA AI — local template for: $prompt
# (Real AI code generation is being connected.)

def main():
    print("Hello from NEXORA AI")


if __name__ == "__main__":
    main()
''',
      'Web' => '''
<!-- NEXORA AI — local template for: $prompt -->
<!-- (Real AI code generation is being connected.) -->
<!DOCTYPE html>
<html>
  <head><title>NEXORA App</title></head>
  <body>
    <h1>Hello from NEXORA AI</h1>
  </body>
</html>
''',
      _ => '''
// NEXORA AI — pick a language tab (Flutter / Python / Web)
// to generate a starter snippet for: $prompt
// (Real AI code generation is being connected.)
''',
    };
  }

  Future<void> _generate() async {
    if (_promptController.text.trim().isEmpty || _isGenerating) return;
    setState(() => _isGenerating = true);
    // TODO(coding agent): call the real code model here.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _code = _localTemplate(_promptController.text.trim());
      _isGenerating = false;
    });
  }

  Future<void> _copyCode() async {
    if (_code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Code copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Coding Assistant'),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final lang in _languages)
                  Padding(
                    padding: const EdgeInsets.only(right: NexoraSpacing.sm),
                    child: ChoiceChip(
                      label: Text(lang),
                      selected: _language == lang,
                      onSelected: (_) {
                        setState(() => _language = lang);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          TextField(
            controller: _promptController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Describe the code you want…',
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          EmeraldGradientButtonFull(
            label: 'Generate Code',
            icon: Icons.code_outlined,
            isLoading: _isGenerating,
            onPressed: _generate,
          ),
          const SizedBox(height: NexoraSpacing.md),
          if (_code.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(NexoraSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _language,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                color: NexoraColors.brightEmerald,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        TextButton.icon(
                          onPressed: _copyCode,
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('Copy Code'),
                        ),
                      ],
                    ),
                    const Divider(),
                    SelectableText(
                      _code,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
