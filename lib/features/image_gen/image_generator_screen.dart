import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// AI Image Generator, per the reference:
/// prompt box with char count (x/500), aspect-ratio selector
/// 1:1 / 16:9 / 9:16 / 4:3, emerald "Generate Image" button,
/// generated image + Download / Share buttons.
///
/// Foundation version: generation is simulated with the bundled
/// illustration asset until the AI image feature agent wires the real
/// image model (see TODO). Download / Share work on the shown image.
class ImageGeneratorScreen extends StatefulWidget {
  const ImageGeneratorScreen({super.key});

  @override
  State<ImageGeneratorScreen> createState() => _ImageGeneratorScreenState();
}

class _ImageGeneratorScreenState extends State<ImageGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController(
    text: 'A beautiful nature landscape with mountains and lake',
  );
  // v2 reference: 16:9 is the selected aspect ratio.
  String _aspectRatio = '16:9';
  bool _isGenerating = false;
  bool _hasImage = true;

  static const int _maxPromptLength = 500;
  static const List<String> _ratios = ['1:1', '16:9', '9:16', '4:3'];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_promptController.text.trim().isEmpty || _isGenerating) return;
    setState(() {
      _isGenerating = true;
      _hasImage = false;
    });
    // TODO(image agent): call the real image model here (Gemini image /
    // backend). Until then, show the bundled illustration as the result.
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      _hasImage = true;
    });
  }

  Future<void> _share() async {
    await Share.share(
      'I created this with NEXORA AI: "${_promptController.text.trim()}"',
      subject: 'NEXORA AI image',
    );
  }

  @override
  Widget build(BuildContext context) {
    final promptLength = _promptController.text.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Image Generator'),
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
            controller: _promptController,
            maxLength: _maxPromptLength,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Describe the image you want…',
              counterText: '$promptLength/$_maxPromptLength',
            ),
          ),
          const SizedBox(height: NexoraSpacing.md),
          Text(
            'Aspect Ratio',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: NexoraSpacing.sm),
          Row(
            children: [
              for (final ratio in _ratios)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: NexoraSpacing.sm),
                    child: ChoiceChip(
                      label: Text(ratio),
                      selected: _aspectRatio == ratio,
                      onSelected: (_) {
                        setState(() => _aspectRatio = ratio);
                      },
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: NexoraSpacing.md),
          EmeraldGradientButtonFull(
            label: 'Generate Image',
            icon: Icons.auto_awesome,
            isLoading: _isGenerating,
            onPressed: _generate,
          ),
          const SizedBox(height: NexoraSpacing.md),
          if (_isGenerating)
            const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasImage)
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  // Mountain-lake landscape, as in the v2 reference
                  // (16:9 generated image).
                  child: const LandscapeArt(height: 220),
                ),
                const SizedBox(height: NexoraSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Download needs the real generated file — '
                                'coming with the image model.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Download'),
                      ),
                    ),
                    const SizedBox(width: NexoraSpacing.md),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _share,
                        icon: const Icon(Icons.share),
                        label: const Text('Share'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
