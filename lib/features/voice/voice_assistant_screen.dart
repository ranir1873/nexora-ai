import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/services/ai_settings.dart';
import '../../core/services/gemini_client.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/nexora_logo.dart';
import '../../widgets/waveform.dart';

/// AI Voice Assistant, per the reference:
/// big glowing mic circle, "Tap to Speak / Speak now...",
/// animated waveform, red Stop button + Text button.
///
/// v1.2: tapping the mic uses the phone's real speech recognition
/// (speech_to_text — free, uses Android's recogniser, no key needed).
/// The transcript is sent to real Gemini (needs the key in Settings)
/// and the reply is shown as text. If this phone has no speech
/// recognition, the screen says so honestly — it never pretends to
/// have heard anything. The Text button switches to a text input mode.
class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() =>
      _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> {
  final SpeechToText _speech = SpeechToText();
  bool _listening = false;
  bool _textMode = false;
  final TextEditingController _textController = TextEditingController();
  String _heardText = '';
  String _aiReply = '';
  bool _replying = false;

  @override
  void dispose() {
    _speech.stop();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      if (_heardText.isNotEmpty) await _askAi(_heardText);
      return;
    }
    final available = await _speech.initialize(
      onError: (_) {
        if (mounted) {
          setState(() {
            _listening = false;
            _heardText =
                'এই ফোনে speech recognition চালু করা যায়নি — Text বোতামে লিখে কথা বলো।';
          });
        }
      },
    );
    if (!available) {
      setState(() {
        _heardText =
            'এই ফোনে speech recognition পাওয়া যায়নি — Text বোতামে লিখে কথা বলো।';
      });
      return;
    }
    // Prefer a Bengali recogniser when the phone offers one.
    String? localeId;
    try {
      final locales = await _speech.locales();
      final bengali = locales.where((l) => l.localeId.startsWith('bn'));
      if (bengali.isNotEmpty) localeId = bengali.first.localeId;
    } catch (_) {
      localeId = null;
    }
    setState(() {
      _listening = true;
      _heardText = '';
      _aiReply = '';
    });
    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: localeId),
      onResult: (result) {
        setState(() => _heardText = result.recognizedWords);
        if (result.finalResult) {
          _speech.stop();
          setState(() => _listening = false);
          if (_heardText.isNotEmpty) _askAi(_heardText);
        }
      },
    );
  }

  Future<void> _askAi(String text) async {
    if (text.trim().isEmpty || _replying) return;
    final aiSettings = ref.read(aiSettingsProvider);
    if (!aiSettings.hasGeminiKey) {
      setState(() => _aiReply = kGeminiKeyNeededMessage);
      return;
    }
    setState(() => _replying = true);
    try {
      final client = GeminiClient(apiKey: aiSettings.geminiApiKey);
      final reply = await client.generateText(
        text,
        systemPrompt: kNexoraSystemPrompt,
      );
      if (!mounted) return;
      setState(() {
        _aiReply = reply;
        _replying = false;
      });
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _aiReply = '⚠️ ${e.userMessage}';
        _replying = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _aiReply = '⚠️ কিছু একটা ভুল হয়েছে — আবার চেষ্টা করো।';
        _replying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Voice Assistant'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: NexoraSpacing.md),
            child: Center(child: CrownIcon(size: 22)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(NexoraSpacing.lg),
        child: Column(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: _toggleListening,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _listening
                      ? NexoraGradients.emeraldGlow
                      : NexoraGradients.emerald,
                  boxShadow: AppTheme.glowShadow(blur: 40, opacity: 0.5),
                ),
                child: Icon(
                  _listening ? Icons.mic : Icons.mic_none,
                  color: Colors.white,
                  size: 72,
                ),
              ),
            ),
            const SizedBox(height: NexoraSpacing.lg),
            Text(
              _listening ? 'Speak now…' : 'Tap to Speak',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: NexoraSpacing.xs),
            Text(
              _listening
                  ? 'Listening… tap again to stop'
                  : 'Tap the mic and talk to NEXORA',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                  ),
            ),
            const SizedBox(height: NexoraSpacing.xl),
            AnimatedWaveform(isActive: _listening),
            const SizedBox(height: NexoraSpacing.md),
            if (_heardText.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(NexoraSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'You said:',
                        style: TextStyle(
                          color: NexoraColors.brightEmerald,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(_heardText),
                    ],
                  ),
                ),
              ),
            if (_replying)
              const Padding(
                padding: EdgeInsets.only(top: NexoraSpacing.md),
                child: CircularProgressIndicator(),
              )
            else if (_aiReply.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: NexoraSpacing.md),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(NexoraSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'NEXORA:',
                          style: TextStyle(
                            color: NexoraColors.brightEmerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(_aiReply),
                      ],
                    ),
                  ),
                ),
              ),
            if (_textMode)
              TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  hintText: 'Type instead of speaking…',
                ),
                onSubmitted: (value) {
                  setState(() {
                    _heardText =
                        value.isEmpty ? _heardText : 'You typed: "$value"';
                    _textMode = false;
                    _textController.clear();
                  });
                  if (value.isNotEmpty) _askAi(value);
                },
              ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'voice-stop',
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      onPressed: _listening ? _toggleListening : null,
                      child: const Icon(Icons.close),
                    ),
                    const SizedBox(height: NexoraSpacing.sm),
                    const Text('Stop'),
                  ],
                ),
                const SizedBox(width: NexoraSpacing.xl),
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'voice-text',
                      onPressed: () {
                        setState(() => _textMode = !_textMode);
                      },
                      child: const Icon(Icons.text_fields),
                    ),
                    const SizedBox(height: NexoraSpacing.sm),
                    const Text('Text'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: NexoraSpacing.md),
          ],
        ),
      ),
    );
  }
}
