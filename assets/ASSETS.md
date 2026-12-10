# NEXORA AI — Asset Library

All assets are **original, programmatically drawn** vector-style illustrations (Python 3 + PIL, generator: `../gen_assets.py`). No stock images, no copyrighted logos, no watermarks.

## Palette (only these colours)

| Name | Hex |
|---|---|
| Deep Navy | `#101F2A` |
| Emerald | `#0B6B4A` |
| Bright Emerald | `#19A77A` |
| White | `#FFFFFF` |
| Dark Surface | `#172B36` |
| Light BG | `#F5F8F7` |

## Canonical files (PNG is canonical; WebP is an optional copy)

| File | Dimensions | Size | Intended use |
|---|---|---|---|
| `animations/loading.json` | 200x200, 60f @30fps | 1,760 B (1.7 KiB) | Lottie loading animation (pulsing emerald dot ring) |
| `animations/loading_note.md` | — | 1,122 B (1.1 KiB) | Fallback note if Lottie is not a dependency |
| `fonts/README.md` | — | 393 B (0.4 KiB) | Notes that system fonts are used (no bundled font files) |
| `icons/icon_build.png` | 96x96 | 446 B (0.4 KiB) | Bottom nav / Build tab glyph |
| `icons/icon_chat.png` | 96x96 | 456 B (0.4 KiB) | Bottom nav / Chat tab glyph |
| `icons/icon_create.png` | 96x96 | 783 B (0.8 KiB) | Bottom nav / Create tab glyph |
| `icons/icon_home.png` | 96x96 | 350 B (0.3 KiB) | Bottom nav / Home tab glyph |
| `icons/icon_projects.png` | 96x96 | 314 B (0.3 KiB) | Bottom nav / Projects tab glyph |
| `icons/icon_settings.png` | 96x96 | 666 B (0.7 KiB) | Settings tab / gear glyph |
| `images/ai_brain.png` | 800x800 | 16,343 B (16.0 KiB) | AI Home hero / brain illustration |
| `images/build_hub.png` | 800x800 | 13,770 B (13.4 KiB) | Build Hub (app builder) feature card/hero |
| `images/coding.png` | 800x800 | 13,599 B (13.3 KiB) | Coding Assistant feature card/hero |
| `images/document_assistant.png` | 800x800 | 10,163 B (9.9 KiB) | Document Assistant feature card/hero |
| `images/empty_chat.png` | 800x600 | 19,625 B (19.2 KiB) | Chat empty state (no messages yet) |
| `images/empty_projects.png` | 800x600 | 12,029 B (11.7 KiB) | Projects empty state (no projects yet) |
| `images/game_builder.png` | 800x800 | 15,455 B (15.1 KiB) | Game Builder feature card/hero |
| `images/image_generator.png` | 800x800 | 18,414 B (18.0 KiB) | Image Generator feature card/hero |
| `images/search.png` | 800x800 | 11,717 B (11.4 KiB) | Web Search feature card/hero |
| `images/splash_art.png` | 1080x1920 | 45,894 B (44.8 KiB) | Full-screen splash background (1080x1920) |
| `images/voice_assistant.png` | 800x800 | 12,218 B (11.9 KiB) | Voice Assistant feature card/hero |
| `images/website_builder.png` | 800x800 | 13,463 B (13.1 KiB) | Website Builder feature card/hero |
| `logo/app_logo.png` | 1024x1024 | 15,137 B (14.8 KiB) | App launcher icon / store icon (1024px master) |
| `logo/splash_logo.png` | 512x512 | 7,096 B (6.9 KiB) | Splash screen logo mark |

**PNG + JSON + docs total: 231,213 B (225.8 KiB).** PNG images alone: 227,938 B.

## WebP copies (same artwork, optional — PNG remains the referenced file)

| File | Dimensions | Size |
|---|---|---|
| `images/ai_brain.webp` | 800x800 | 22,174 B |
| `images/build_hub.webp` | 800x800 | 10,450 B |
| `images/coding.webp` | 800x800 | 8,372 B |
| `images/document_assistant.webp` | 800x800 | 8,298 B |
| `images/empty_chat.webp` | 800x600 | 12,916 B |
| `images/empty_projects.webp` | 800x600 | 8,854 B |
| `images/game_builder.webp` | 800x800 | 12,410 B |
| `images/image_generator.webp` | 800x800 | 12,830 B |
| `images/search.webp` | 800x800 | 12,802 B |
| `images/splash_art.webp` | 1080x1920 | 42,546 B |
| `images/voice_assistant.webp` | 800x800 | 10,786 B |
| `images/website_builder.webp` | 800x800 | 10,378 B |
| `icons/icon_build.webp` | 96x96 | 542 B |
| `icons/icon_chat.webp` | 96x96 | 808 B |
| `icons/icon_create.webp` | 96x96 | 760 B |
| `icons/icon_home.webp` | 96x96 | 552 B |
| `icons/icon_projects.webp` | 96x96 | 392 B |
| `icons/icon_settings.webp` | 96x96 | 962 B |
| `logo/app_logo.webp` | 1024x1024 | 12,942 B |
| `logo/splash_logo.webp` | 512x512 | 5,790 B |

WebP copies total: 195,564 B. **Grand total (all files in `assets/`, including this ASSETS.md at 4,655 B): 431,432 B (421.3 KiB).**

## Verification

Every PNG/WebP was re-opened with PIL (`Image.open` + `verify()`) and its dimensions/sizes recorded above. `animations/loading.json` was parsed as JSON (Lottie v5.7.4, 200×200, 2 layers, 60 frames @ 30 fps). `~/workspace/nexora-ai/` (Java v1) was not touched.

## Flutter usage

```yaml
flutter:
  assets:
    - assets/logo/
    - assets/images/
    - assets/icons/
    - assets/animations/
```

Reference PNGs, e.g. `Image.asset('assets/images/ai_brain.png')`. For loading, see `animations/loading_note.md` (Lottie optional; pulsing-logo fallback needs no new dependency).

