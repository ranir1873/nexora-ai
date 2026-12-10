# NEXORA AI — Flutter (Ultimate, v1.2.0)

**NEXORA AI** — a free AI super app (no ads, no payments, no subscriptions).
Package: `com.nexora.ai` · Version 1.2.0 (versionCode 3) · Android 6.0+ (minSdk 23, targetSdk 34)

> **Guest-first — NO LOGIN.** There is no login screen, no email OTP, no
> sign-in/sign-up and no Supabase Auth gate. The app opens on the Splash
> screen, then goes directly to the Home Dashboard as a guest. All data
> lives in local SQLite on the phone. Supabase is optional cloud storage
> only, never a login gate.

## UI reference

The UI follows Raj's final reference v2: `docs/ui-reference-v2.png`
(also `docs/ui-reference.png` = v1, superseded). Premium dark navy
`#101F2A` + neon emerald `#19A77A` / `#0B6B4A`, glowing "N" logo, robot
art, dark cards, emerald gradient buttons. Dark mode is the default;
light mode is available in Settings.

HTML preview for approval: `preview-nexora-v2.html` (all 9 screens in
order: Splash, Home, AI Chat, Image Generator, Voice, Search, Build Hub,
My Projects, Settings).

## Screens (all in `lib/`)

| Screen | Route | File |
|---|---|---|
| Splash / Loading | `/splash` (initial) | `lib/features/splash/splash_screen.dart` |
| Home Dashboard | `/home` | `lib/features/home/home_screen.dart` |
| AI Chat | `/chat` | `lib/features/chat/chat_screen.dart` |
| AI Image Generator | `/image-generator` | `lib/features/image_gen/image_generator_screen.dart` |
| AI Voice Assistant | `/voice-assistant` | `lib/features/voice/voice_assistant_screen.dart` |
| AI Search | `/search` | `lib/features/search/search_screen.dart` |
| AI Coding Assistant | `/coding-assistant` | `lib/features/coding/coding_assistant_screen.dart` |
| Build Hub | `/build-hub` | `lib/features/build_hub/build_hub_screen.dart` |
| My Projects | `/projects` | `lib/features/projects/projects_screen.dart` |
| Documents | `/documents` | `lib/features/documents/documents_screen.dart` |
| Create hub (central +) | `/create` | `lib/features/create/create_screen.dart` |
| Settings | `/settings` | `lib/features/settings/settings_screen.dart` |

Bottom nav: Home, Chat, central **+** (Create), Build, Projects.

## Architecture

- **State:** `flutter_riverpod` — `lib/core/providers/providers.dart`
  (theme mode, language Bengali/Hindi/English, local guest user).
- **Navigation:** `go_router` — `lib/core/router/app_router.dart`
  (StatefulShellRoute bottom-nav shell + pushed feature screens).
- **Theme:** Material 3, dark-first — `lib/core/theme/app_theme.dart`.
- **Network:** `dio` — `lib/core/network/api_client.dart` (backend client;
  no auth headers; guest endpoints need no login).
- **Local data:** `sqflite` — `lib/core/data/guest_database.dart`
  (tables `chats`, `projects`, `build_jobs`; sample projects seeded once).
- **Config:** plain constants in `lib/core/config/app_config.dart`.
  No secrets are bundled. API keys (Gemini / Supabase / GitHub) are
  entered by the user in Settings on their own phone, never hardcoded.
- **Fonts:** system fonts only (no `google_fonts`) so release builds
  work fully offline. Flutter 3.50 moved Material widgets to the
  `material_ui` package — this project imports
  `package:material_ui/material_ui.dart` instead of the deprecated
  `package:flutter/material.dart`.

## Build environment (this VM)

Flutter Stable 3.50.2 is installed at `~/workspace/tools/flutter/flutter`
(Dart 3.14.2). JDK 17 is at `~/workspace/tools/jdk-17`, Android SDK at
`~/Android/Sdk` (platform android-36 + build-tools 36.0.0 installed
manually via curl — the sdkmanager's legacy downloader cannot tunnel
through the authenticated egress proxy; see `~/workspace/tools/flutter-env.sh`).

Before any flutter command, source the env file:

```sh
source ~/workspace/tools/flutter-env.sh
cd ~/workspace/nexora-ai-flutter
flutter pub get
flutter analyze
flutter test
```

## Release signing

Release builds currently sign with the **debug** keystore (see
`android/app/build.gradle.kts` — `signingConfig = signingConfigs.debug`).
That is fine for side-load / testing builds. **Before any store release:**

1. Create a real release keystore (keep it OUT of git):
   ```sh
   keytool -genkeypair -v -keystore ~/nexora-release.keystore \
     -alias nexora -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Create `android/key.properties` (never commit it):
   ```properties
   storePassword=<store password>
   keyPassword=<key password>
   keyAlias=nexora
   storeFile=<absolute path to ~/nexora-release.keystore>
   ```
3. In `android/app/build.gradle.kts`, add a `release` signing config
   that reads `key.properties` and point the release build type at it
   (the standard Flutter documented setup).

## APK build status

**v1.1.0 was built on GitHub Actions (run 6, Java 21) and delivered to
Raj; v1.2.0 uses the same path.** LOCAL BUILD BLOCKED (verified
2026-12-10, 3 attempts): `flutter build apk --release` and
`./gradlew assembleRelease --no-daemon` fail in ~5 s with Gradle error
"Could not dispatch a message to the daemon" — this VM's sandbox blocks
the loopback TCP Gradle needs. **Working path — free GitHub Actions:**
`.github/workflows/build-apk.yml` (push to `main` or run manually →
release APK artifact, no secrets needed for the debug-signed build).
Pushes go through the `custom.github` Secure Vault credential via
`~/workspace/custom-connectors/custom.github/bin/gh.py` (Git Data API —
local `.git/config` is quarantined; do not rely on local `git push`).
Artifact download: `gh.py download-artifact` is broken (redirect
refused) — use `/tmp/dl_artifact.py`, which captures the 302 Location
via the Secure Vault surrogate and follows it without the auth header.

## What is real in v1.2.0 (and what is still limited)

**Real — needs the user's own free Gemini API key once in
Settings → AI সেটআপ (stored only on the phone, never hardcoded):**
- AI chat: real Gemini `gemini-2.5-flash` replies (Bengali/Hindi/English),
  markdown rendering, saved to local SQLite. No key → honest Bengali
  setup message, never a fake answer.
- Image generation: real Gemini `gemini-2.5-flash-image`; the returned
  image is shown, downloaded and shared. No key → honest setup message,
  never the old drawn landscape as if generated.
- AI Coding: real Gemini code generation (Flutter / Python / Web).
- Build Hub: real Gemini generates a complete small Flutter/website
  project (file list + code viewer + ZIP export). With a GitHub token +
  username in Settings, "Push to GitHub" creates the repo, uploads the
  files and triggers the GitHub Actions APK workflow.
- AI Search explain: real Gemini explanation of the web results.

**Real — no key needed:**
- AI Search: real web results via DuckDuckGo (free, keyless); tapping a
  result opens it in the browser.
- Voice: real on-device speech recognition (`speech_to_text`, free,
  uses Android's recogniser); the transcript is answered by Gemini
  (key needed for the answer only). If the phone has no recogniser, the
  screen says so honestly.

**Still limited (honest limits):**
- AI features need internet + the user's own free Gemini key; the free
  tier's daily quota applies (the app says so on HTTP 429).
- No on-phone APK compilation — Build Hub pushes code to GitHub and
  GitHub Actions builds the APK in the cloud.
- News / Videos / More search tabs are not wired yet (Web search is).
- No real ads; no payments anywhere; no login/OTP anywhere.
