import '../../../core/engine/level_generator.dart';
import '../domain/level.dart';

/// Drives the campaign's difficulty curve and produces the [PlayableLevel]
/// for any campaign level number, forever.
///
/// The first 2000 levels are the game's curated "handcrafted-feel"
/// campaign: each has a fixed, reproducible seed (its own level number),
/// so the same level 743 is identical for every player and can be
/// balanced/tuned centrally by changing the progression tables below —
/// without shipping 2000 hand-authored JSON files. Levels beyond 2000
/// continue on the same curve indefinitely (Infinite Mode), reusing the
/// exact same generator and solver-backed guarantee of solvability.
abstract final class LevelCatalog {
  static const int curatedLevelCount = 2000;

  static PlayableLevel levelFor(int number) {
    assert(number >= 1);
    final (rows, cols) = _boardSizeFor(number);
    final difficulty = _difficultyFor(number);
    final generated = LevelGenerator.generate(
      seed: _seedFor(number),
      rows: rows,
      cols: cols,
      difficulty: difficulty,
    );
    return PlayableLevel.fromGenerated(
      generated,
      number: number,
      source: number <= curatedLevelCount
          ? LevelSource.handcrafted
          : LevelSource.proceduralCampaign,
    );
  }

  /// A large odd multiplier keeps consecutive level seeds from producing
  /// visually-similar scrambles while remaining fully deterministic.
  static int _seedFor(int number) => number * 7919 + 104729;

  static (int, int) _boardSizeFor(int number) {
    if (number <= 10) return (3, 3);
    if (number <= 40) return (4, 4);
    if (number <= 100) return (5, 5);
    if (number <= 250) return (5, 6);
    if (number <= 500) return (6, 6);
    if (number <= 900) return (6, 7);
    if (number <= 1400) return (7, 7);
    if (number <= curatedLevelCount) return (7, 8);
    // Infinite mode beyond the curated campaign: gently keeps growing
    // every 500 levels, capped at a size that stays 60fps on-device.
    final growth = ((number - curatedLevelCount) ~/ 500).clamp(0, 3);
    return (8 + growth, 8 + growth);
  }

  static Difficulty _difficultyFor(int number) {
    if (number <= 5) return Difficulty.tutorial;
    if (number <= 60) return Difficulty.easy;
    if (number <= 300) return Difficulty.medium;
    if (number <= 800) return Difficulty.hard;
    if (number <= curatedLevelCount) return Difficulty.expert;
    return Difficulty.master;
  }
}
