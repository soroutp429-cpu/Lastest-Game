# Arrow Flow

An original rotational-arrow puzzle game for Android, built with Flutter.
Inspired by the *mechanic* of arrow-rotation puzzles only — all code, UI,
copy, color palette, and asset plan here are original to this project.

## What "done" means in this README

This is being built with you in **phases**, committed as real files each
time, rather than as one unverifiable code dump. This phase (Phase 1) is
the foundation: **the actual game is fully playable end to end.** Phases
2+ (below) layer in monetization, persistence, full progression, and
audio/art assets.

I do not have a Flutter/Android build environment or network access in
the tool that generated this project, so nothing here has been compiled
or run on a device by me. Everything is written to compile against
current stable Flutter/Dart APIs, and the logic-heavy parts (the engine,
solver, and generator) have real unit tests you can run yourself — but
**you are the first person to actually build this,** and I'd rather tell
you that plainly than imply otherwise.

---

## What's implemented right now (Phase 1)

### Game engine (`lib/core/engine/`) — pure Dart, zero Flutter dependency
- `ArrowDirection` — the 4 rotation states.
- `PuzzleGrid` — immutable board state, flat-array storage for cheap
  copy/hash/equality.
- `PuzzleEngine` — the rules: tapping a cell rotates it and its
  orthogonal neighbours (a "plus" shape) one quarter-turn clockwise; the
  board is solved when every arrow points the same direction.
- `PuzzleSolver` — a real IDA* (iterative-deepening A*) solver with an
  admissible heuristic, used for the in-game Hint button and for scoring
  star ratings. Full algorithmic reasoning is documented in the file.
- `LevelGenerator` — procedurally generates levels that are **provably
  solvable by construction** (scrambled forward from a solved grid using
  modular arithmetic that makes the inverse always exist), then
  cross-validates against the real solver on boards small enough to
  brute-force. This is what satisfies "impossible levels must never
  exist" — read the doc comment in `level_generator.dart` for the exact
  math. Every seed is deterministic and reproducible.
- `LevelCatalog` — deterministic difficulty/board-size curve mapping
  level number → generated level, forever. Levels 1–2000 are the fixed
  "campaign" (same seed formula = same level for every player, tunable
  centrally); levels beyond 2000 continue on the same curve as **Infinite
  Mode** without needing separate content.

### Gameplay (`lib/features/game/`, `lib/features/home/`, `lib/features/levels/`)
- Full play loop: tap to rotate, undo, restart, hint (highlights the
  optimal next cell rather than auto-solving), move counter, timer, win
  detection, 3-star rating scaled to each level's own optimal move count.
- Riverpod (`StateNotifier`, `autoDispose.family`) manages state per
  level attempt so leaving a level cleanly disposes its timer/state.
- Victory dialog with confetti, haptic feedback on tap/win, animated
  arrow rotation, gradient board with shadow, level-select grid.
- Material 3 theming with an original color palette (`app_colors.dart`),
  light + dark themes, Google Fonts (Nunito/Baloo2 — bundled via the
  `google_fonts` package, which downloads and caches the font files
  under Google's open-source font licenses at first run).

### Tests (`test/`)
- `puzzle_engine_test.dart` — verifies rotation shape, edge/corner
  clipping, the 4-taps-is-a-no-op property, and move commutativity.
- `level_generator_test.dart` — verifies generated levels are never
  pre-solved, their reference solution always actually solves them
  (checked across 20 seeds at multiple sizes up to 7×8), generation is
  deterministic per seed, and the daily-challenge seed is stable across a
  UTC day.

Run them with:
```bash
flutter test
```

---

## What's NOT in this phase yet (honest roadmap)

I said no placeholders, so rather than stub these out badly, they're
simply not here yet — they're next:

- **Persistence (Hive)** — progress, stats, and settings are in-memory
  only right now; nothing survives an app restart yet.
- **Monetization** — `google_mobile_ads` and `in_app_purchase` are in
  `pubspec.yaml` but not wired to any screen. The manifest currently
  points at Google's official *test* AdMob App ID so the project doesn't
  crash on launch — swap it for your real one before release (see below).
- **Daily Challenge / Endless Mode screens** — the generator already
  supports both (`LevelGenerator.seedForDailyChallenge`, unbounded
  `LevelCatalog` beyond level 2000); they need their own screens.
- **Settings, Statistics, Achievements, Shop (themes/skins/coins)** —
  not built yet.
- **Tutorial flow** — levels 1–5 already generate at `Difficulty.tutorial`
  with 2-move scrambles, but there's no guided first-run overlay yet.
- **Original audio** (SFX + music) and **final art assets** (app icon,
  arrow skins, board skins, illustrations) — I can't generate audio files
  or final production art in this tool. The audio system, once wired,
  will expect royalty-free files you supply or commission; I can point
  you to appropriate sources when we get to that phase.
- **Privacy Policy / Terms screens, Rate/Share/Restore Purchases** — not
  built yet.

None of the above are hard — the architecture (Clean layers: `core` →
`features/*/domain` → `application` → `presentation`) was set up
specifically so each of these slots in without touching the engine.

---

## Project structure

```
lib/
  core/
    engine/        # PuzzleGrid, PuzzleEngine, PuzzleSolver, LevelGenerator — pure Dart
    theme/          # Material 3 theme + original color palette
  features/
    game/
      domain/       # GameState
      application/  # GameController (Riverpod StateNotifier)
      presentation/ # GameScreen + widgets (PuzzleBoard, ArrowTile)
    levels/
      domain/       # PlayableLevel
      application/  # LevelCatalog (difficulty/size progression)
    home/
      presentation/ # HomeScreen (level select)
  main.dart
test/
  puzzle_engine_test.dart
  level_generator_test.dart
android/            # standard Flutter Android embedding v2 project
```

---

## Building the project

### Prerequisites
- Flutter SDK, current stable channel — https://docs.flutter.dev/get-started/install
- Android SDK (installed automatically if you use Android Studio)
- A JDK 17 (bundled with recent Android Studio)

### First-time setup
```bash
cd arrow_flow
flutter pub get

cp android/local.properties.example android/local.properties
# edit android/local.properties: point sdk.dir / flutter.sdk at your paths
```

### Run in debug
```bash
flutter run
```

### Run the tests
```bash
flutter test
```

### Build a debug/unsigned release APK (works out of the box)
```bash
flutter build apk --debug
# or, release build signed with the debug key (fine for local testing,
# NOT for Play Store — see Signing below):
flutter build apk --release
```

### Signing & release build for Google Play
1. Generate a release keystore (keep this file and its passwords safe —
   losing it means you can never update the app again):
   ```bash
   keytool -genkey -v -keystore arrowflow-release.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias arrowflow
   ```
2. ```bash
   cp android/key.properties.example android/key.properties
   # fill in storePassword / keyPassword / keyAlias / storeFile
   ```
   `android/key.properties` is git-ignored — never commit it.
3. Build the release artifacts:
   ```bash
   flutter build apk --release      # arrow_flow/build/app/outputs/flutter-apk/app-release.apk
   flutter build appbundle --release # arrow_flow/build/app/outputs/bundle/release/app-release.aab
   ```
   Upload the `.aab` to Google Play Console; keep the `.apk` for direct
   testing/sideloading.

### Monetization setup (before going live)
- Replace the test AdMob App ID in
  `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`)
  with your real one from https://apps.admob.com.
- Ad unit IDs will need to be wired into the (not-yet-built) ad-serving
  code in Phase 2 — don't ship test ad unit IDs in production.

---

## Design notes worth knowing

- **Why the engine has no Flutter import anywhere:** `core/engine` is
  pure Dart on purpose. It's unit-testable without a widget test runner,
  reusable if you ever wanted a CLI level-balancer or a web version, and
  it's what makes "impossible levels must never exist" an actually
  checkable claim rather than a hope.
- **Why 2000 levels aren't 2000 JSON files:** hand-authoring and shipping
  2000 individual level files is a lot of binary weight and a lot of
  manual design work with no guarantee of quality/difficulty consistency.
  Instead, `LevelCatalog` defines the *curve* (board size + difficulty
  per level number) once, and `LevelGenerator` deterministically produces
  an identical, provably-solvable level for that number every time. This
  is easier to balance (edit one table, not 2000 files) and trivially
  extends to infinite levels using the same code path.

## Next phase

Tell me which of the "not in this phase yet" items to build next, or say
"continue" and I'll proceed in the order: Hive persistence → Settings/
Statistics → Daily Challenge & Endless screens → Shop & unlockables →
Ads/IAP wiring → Tutorial overlay → Privacy/Terms/Rate/Share → asset
pass. Each phase will land as real, runnable files the same way this one
did.
