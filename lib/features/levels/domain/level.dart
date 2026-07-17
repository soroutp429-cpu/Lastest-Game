import '../../../core/engine/level_generator.dart';
import '../../../core/engine/puzzle_grid.dart';

/// Where a level came from — affects things like how it's identified and
/// whether it counts toward "handcrafted levels cleared" stats.
enum LevelSource { handcrafted, proceduralCampaign, dailyChallenge, endless }

/// The single model the game screen plays, regardless of whether the
/// puzzle underneath was hand-authored or generated. Keeping one shape
/// here means [GameController] never needs to know the difference.
class PlayableLevel {
  final String id;
  final int number;
  final LevelSource source;
  final PuzzleGrid initialGrid;
  final int rows;
  final int cols;
  final Difficulty difficulty;
  final int optimalMoveCount;

  const PlayableLevel({
    required this.id,
    required this.number,
    required this.source,
    required this.initialGrid,
    required this.rows,
    required this.cols,
    required this.difficulty,
    required this.optimalMoveCount,
  });

  factory PlayableLevel.fromGenerated(
    GeneratedLevel generated, {
    required int number,
    required LevelSource source,
  }) {
    return PlayableLevel(
      id: '${source.name}_${generated.seed}',
      number: number,
      source: source,
      initialGrid: generated.grid,
      rows: generated.rows,
      cols: generated.cols,
      difficulty: generated.difficulty,
      optimalMoveCount: generated.optimalMoveCount,
    );
  }

  /// Star thresholds scale with the level's own optimal solution so a
  /// 3-move tutorial level and a 40-move expert level are equally fair to
  /// three-star: solve at-or-under optimal for 3 stars, within 50% extra
  /// moves for 2, otherwise 1 star for any valid clear.
  int starsForMoveCount(int moves) {
    if (moves <= optimalMoveCount) return 3;
    if (moves <= (optimalMoveCount * 1.5).ceil()) return 2;
    return 1;
  }
}
