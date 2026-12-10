import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_ai/core/services/ai_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AiSettingsNotifier saves, loads and clears keys', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final notifier = AiSettingsNotifier(prefs);

    expect(notifier.state.hasGeminiKey, isFalse);
    expect(notifier.state.hasGithub, isFalse);

    await notifier.save(
      const AiSettings(
        geminiApiKey: '  test-gemini-key  ',
        backendUrl: 'https://example.com',
        githubToken: 'ghp_test',
        githubUsername: 'ranir1873',
      ),
    );
    // Values are trimmed on save.
    expect(notifier.state.geminiApiKey, 'test-gemini-key');
    expect(notifier.state.hasGeminiKey, isTrue);
    expect(notifier.state.hasGithub, isTrue);

    // A fresh notifier over the same prefs reloads the saved values.
    final reloaded = AiSettingsNotifier(prefs);
    expect(reloaded.state.geminiApiKey, 'test-gemini-key');
    expect(reloaded.state.githubUsername, 'ranir1873');

    await notifier.clearGeminiKey();
    expect(notifier.state.hasGeminiKey, isFalse);
    expect(notifier.state.githubToken, 'ghp_test');

    await notifier.clearGithub();
    expect(notifier.state.hasGithub, isFalse);
  });

  test('hasGithub needs both token and username', () {
    expect(
      const AiSettings(githubToken: 'tok').hasGithub,
      isFalse,
    );
    expect(
      const AiSettings(githubUsername: 'user').hasGithub,
      isFalse,
    );
    expect(
      const AiSettings(githubToken: 'tok', githubUsername: 'user').hasGithub,
      isTrue,
    );
  });
}
