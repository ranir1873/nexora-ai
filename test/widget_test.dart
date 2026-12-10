import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexora_ai/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexora_ai/core/providers/providers.dart';

/// Smoke tests: the app boots to Splash, then goes straight to the Home
/// Dashboard as a guest.
///
/// There is deliberately NO login screen: no email field, no OTP field,
/// no sign-in/sign-up button must exist anywhere in the widget tree.
void main() {
  testWidgets('Splash then Home as guest (no login)',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final guest = await SettingsNotifier.loadOrCreateGuest(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          guestUserProvider.overrideWithValue(guest),
        ],
        child: const NexoraApp(),
      ),
    );
    await tester.pump();

    // Splash is showing first: logo, tagline, Get Started.
    expect(find.text('Get Started'), findsOneWidget);
    expect(
      find.text('Your AI. Your Creativity. Your World.'),
      findsOneWidget,
    );

    // After the splash timer, Home Dashboard is visible.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Build Hub'), findsOneWidget);
    // The Ultimate checklist is below the fold: drag the list up, then check.
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('NEXORA AI Ultimate'), findsWidgets);

    // Bottom nav tabs are present (Home, Chat, Build, Projects) plus the
    // central "+" create button.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Build'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);

    // No login / OTP / sign-in UI anywhere. ("No Login Required" in the
    // Ultimate checklist is a statement that there is no login — so check
    // exact login-screen strings, not substrings.)
    expect(find.text('Login'), findsNothing);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Sign up'), findsNothing);
    expect(find.text('OTP'), findsNothing);
    expect(find.text('Enter your email'), findsNothing);
  });

  testWidgets('Tapping Get Started goes to Home immediately',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final guest = await SettingsNotifier.loadOrCreateGuest(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          guestUserProvider.overrideWithValue(guest),
        ],
        child: const NexoraApp(),
      ),
    );
    await tester.pump();

    // The button sits below the fold in the 800x600 test viewport:
    // scroll it into view before tapping.
    await tester.ensureVisible(find.text('Get Started'));
    await tester.pump();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);
  });
}
