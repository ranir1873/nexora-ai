import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/router/app_router.dart';
import '../../core/services/ai_settings.dart';
import '../../core/services/gemini_client.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/nexora_logo.dart';

/// AI Image Generator, per the reference:
/// prompt box with char count (x/500), aspect-ratio selector
/// 1:1 / 16:9 / 9:16 / 4:3, emerald "Generate Image" button,
/// generated image + Download / Share buttons.
///
/// v1.2: generation calls the real Gemini image model
/// (gemini-2.5-flash-image) with the key saved in Settings. With no key
/// the screen shows an honest Bengali setup message — the old drawn
/// landscape is never shown as if it were generated. Download / Share
/// work on the real generated image bytes.
class ImageGeneratorScreen extends ConsumerStatefulWidget {
  const ImageGeneratorScreen({super.key});

  @override
  ConsumerState<ImageGeneratorScreen> createState() =>
      _ImageGeneratorScreenState();
}

class _ImageGeneratorScreenState extends ConsumerState<ImageGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController(
    text: 'A beautiful nature landscape with mountains and lake',
  );
  // v2 reference: 16:9 is the selected aspect ratio.
  String _aspectRatio = '16:9';
  bool _isGenerating = false;
  Uint8List? _imageBytes;
  String? _errorMessage;

  static const int _maxPromptLength = 500;
  static const List<String> _ratios = ['1:1', '16:9', '9:16', '4:3'];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_promptController.text.trim().isEmpty || _isGenerating) return;
    final aiSettings = ref.read(aiSettingsProvider);
    if (!aiSettings.hasGeminiKey) {
      setState(() {
        _errorMessage = kGeminiKeyNeededMessage;
        _imageBytes = null;
      });
      return;
    }
    setState(() {
      _isGenerating = true;
      _imageBytes = null;
      _errorMessage = null;
    });
    try {
      final client = GeminiClient(apiKey: aiSettings.geminiApiKey);
      final bytes = await client.generateImage(
        _promptController.text.trim(),
        aspectRatio: _aspectRatio,
      );
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _imageBytes = bytes;
      });
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = '⚠️ ${e.userMessage}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = '⚠️ কিছু একটা ভুল হয়েছে — আবার চেষ্টা করো।';
      });
    }
  }

  Future<File> _imageFile() async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/nexora_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(_imageBytes!);
    return file;
  }

  Future<void> _download() async {
    if (_imageBytes == null) return;
    final file = await _imageFile();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ছবি সেভ হয়েছে: ${file.path}')),
    );
  }

  Future<void> _share() async {
    if (_imageBytes == null) {
      await Share.share(
        'I created this with NEXORA AI: "${_promptController.text.trim()}"',
        subject: 'NEXORA AI image',
      );
      return;
    }
    final file = await _imageFile();
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'I created this with NEXORA AI: "${_promptController.text.trim()}"',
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
          else if (_errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(NexoraSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_errorMessage!),
                    const SizedBox(height: NexoraSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.settings),
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      label: const Text('Settings খুলুন'),
                    ),
                  ],
                ),
              ),
            )
          else if (_imageBytes != null)
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  child: Image.memory(
                    _imageBytes!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: NexoraSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _download,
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
