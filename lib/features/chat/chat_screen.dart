import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/guest_database.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/services/ai_settings.dart';
import '../../core/services/gemini_client.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/loading_animation.dart';
import '../../widgets/nexora_logo.dart';

/// AI Chat screen, per the reference:
/// brain/neural header art, robot avatar "Online",
/// "Hello! 👋 How can I help you today?", suggestion chips
/// (Write a story, Explain a topic, Generate an image, Write code),
/// message input at bottom.
///
/// Messages are stored in local guest SQLite — no account, no login.
/// v1.2: replies come from real Gemini (gemini-2.5-flash) using the key
/// saved in Settings on the phone. With no key the chat shows an honest
/// Bengali setup message — never a fake AI answer.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  const _ChatMessage({required this.role, required this.content});

  final String role; // 'user' | 'assistant'
  final String content;
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final List<_ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;

  static const List<(String, IconData)> _suggestions = [
    ('Write a story', Icons.auto_awesome),
    ('Explain a topic', Icons.menu_book),
    ('Generate an image', Icons.palette),
    ('Write code', Icons.code),
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    final rows = await db.query(
      'chats',
      where: 'guest_id = ?',
      whereArgs: [guest.id],
      orderBy: 'created_at ASC, id ASC',
      limit: 200,
    );
    if (!mounted) return;
    setState(() {
      _messages.addAll(
        rows.map(
          (r) => _ChatMessage(
            role: r['role'] as String,
            content: r['content'] as String,
          ),
        ),
      );
    });
  }

  Future<void> _saveMessage(String role, String content) async {
    final db = await GuestDatabase.instance();
    final guest = ref.read(guestUserProvider);
    await db.insert('chats', {
      'guest_id': guest.id,
      'role': role,
      'content': content,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _isTyping) return;
    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(role: 'user', content: text));
      _isTyping = true;
    });
    await _saveMessage('user', text);

    // v1.2: real Gemini chat. No key -> honest Bengali setup message,
    // never a fake AI answer. Errors (no internet / bad key / quota)
    // are reported honestly too.
    final aiSettings = ref.read(aiSettingsProvider);
    String reply;
    if (!aiSettings.hasGeminiKey) {
      reply = kGeminiKeyNeededMessage;
    } else {
      try {
        final client = GeminiClient(apiKey: aiSettings.geminiApiKey);
        final history = _messages
            .take(10)
            .map((m) => {'role': m.role, 'content': m.content})
            .toList();
        reply = await client.generateText(
          text,
          systemPrompt: kNexoraSystemPrompt,
          history: history,
        );
      } on GeminiException catch (e) {
        reply = '⚠️ ${e.userMessage}';
      } catch (_) {
        reply = '⚠️ কিছু একটা ভুল হয়েছে — আবার চেষ্টা করো।';
      }
    }
    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(role: 'assistant', content: reply));
      _isTyping = false;
    });
    await _saveMessage('assistant', reply);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showIntro = _messages.isEmpty && !_isTyping;
    return Column(
      children: [
        if (showIntro) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NexoraSpacing.md,
              NexoraSpacing.md,
              NexoraSpacing.md,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    const RobotAvatar(size: 72),
                    Positioned(
                      right: 0,
                      bottom: 6,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: NexoraColors.brightEmerald,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NexoraColors.deepNavy,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: NexoraSpacing.sm),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(NexoraSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello! 👋',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text('How can I help you today?'),
                        SizedBox(height: 4),
                        Text(
                          'Online',
                          style: TextStyle(
                            color: NexoraColors.brightEmerald,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(NexoraSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: NexoraSpacing.sm,
                  runSpacing: NexoraSpacing.sm,
                  children: [
                    for (final (label, icon) in _suggestions)
                      ActionChip(
                        label: Text(label),
                        avatar: Icon(
                          icon,
                          size: 16,
                          color: NexoraColors.brightEmerald,
                        ),
                        onPressed: () => _sendMessage(label),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ] else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(NexoraSpacing.md),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: NexoraSpacing.sm),
                      child: TypingIndicator(),
                    ),
                  );
                }
                final message = _messages[index];
                final isUser = message.role == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: NexoraSpacing.xs,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: NexoraSpacing.md,
                      vertical: NexoraSpacing.sm,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? NexoraColors.emerald
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: isUser
                        ? Text(
                            message.content,
                            style: const TextStyle(color: Colors.white),
                          )
                        : MarkdownBody(
                            data: message.content,
                            styleSheet: MarkdownStyleSheet(
                              p: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        if (showIntro) const Spacer(),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              NexoraSpacing.md,
              0,
              NexoraSpacing.md,
              NexoraSpacing.md,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Type your message…',
                        ),
                      ),
                    ),
                    const SizedBox(width: NexoraSpacing.sm),
                    Container(
                      decoration: BoxDecoration(
                        gradient: NexoraGradients.emerald,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow:
                            AppTheme.glowShadow(blur: 12, opacity: 0.3),
                      ),
                      child: IconButton(
                        onPressed: () => _sendMessage(),
                        icon: const Icon(Icons.send, color: Colors.white),
                        tooltip: 'Send',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NexoraSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () =>
                          context.push(AppRoutes.imageGenerator),
                      icon: const Icon(Icons.image_outlined),
                      tooltip: 'Generate an image',
                    ),
                    IconButton(
                      onPressed: () =>
                          context.push(AppRoutes.voiceAssistant),
                      icon: const Icon(Icons.mic_outlined),
                      tooltip: 'Voice input',
                    ),
                    IconButton(
                      onPressed: () => context.push(AppRoutes.create),
                      icon: const Icon(Icons.more_horiz),
                      tooltip: 'More',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
