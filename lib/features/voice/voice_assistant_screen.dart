import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/nexora_logo.dart';
import '../../widgets/waveform.dart';

/// AI Voice Assistant, per the reference:
/// big glowing mic circle, "Tap to Speak / Speak now...",
/// animated waveform, red Stop button + Text button.
///
/// Foundation version: tapping the mic starts a simulated listening
/// state with the animated waveform; the voice feature agent wires real
/// speech-to-text / text-to-speech here (see TODO). The Text button
/// switches to a text input mode.
class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  bool _listening = false;
  bool _textMode = false;
  final TextEditingController _textController = TextEditingController();
  String _heardText = '';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _toggleListening() {
    setState(() {
      _listening = !_listening;
      if (_listening) {
        _heardText = '';
      } else if (_heardText.isEmpty) {
        // TODO(voice agent): replace with the real transcript.
        _heardText = 'Listening stopped. Speech recognition is being '
            'connected — your voice was not recorded.';
      }
    });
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
                  child: Text(_heardText),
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
                    _heardText = value.isEmpty
                        ? _heardText
                        : 'You typed: "$value"';
                    _textMode = false;
                    _textController.clear();
                  });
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
