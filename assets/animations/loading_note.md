# Loading animation — fallback note

`loading.json` is a minimal, hand-written, valid Lottie file (v5.7.4, 200×200,
60 frames @ 30 fps): a pulsing emerald (#19A77A) dot inside a pulsing emerald
ring, on a transparent background. It uses only standard Lottie shape layers
(ellipse + stroke/fill) and scale/opacity keyframes — no external assets.

## If Lottie is NOT a dependency

- Do **not** add the `lottie` package just for this file. Use the fallback
  instead: show `logo/splash_logo.png` (or the "N" mark) inside a
  `CircularProgressIndicator` / pulsing `AnimatedContainer` in emerald
  (#19A77A) on navy (#101F2A). That gives the same look with zero new
  dependencies.
- If Lottie **is** added later (`flutter pub add lottie`), drop this file in
  as-is with `Lottie.asset('assets/animations/loading.json', width: 120,
  height: 120)` — no changes needed. It was validated as JSON and its
  structure (v/fr/ip/op/w/h/layers/shapes) follows the Lottie schema.

## Colours

- Ring + dot: Bright Emerald #19A77A (rgba 0.098, 0.654, 0.478)
- Background: transparent (place on navy or light surfaces as needed)
