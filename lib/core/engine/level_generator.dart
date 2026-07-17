import 'dart:math';

import 'move.dart';
import 'puzzle_engine.dart';
import 'puzzle_grid.dart';
import 'puzzle_solver.dart';

/// Difficulty tiers used across handcrafted and generated levels alike.
enum Difficulty { tutorial, easy, medium, hard, expert, master }

/// A fully-specified, guaranteed-solvable puzzle level.
class GeneratedLevel {
  final int seed;
  final PuzzleGrid grid;
  final int rows;
  final int cols;
  final Difficulty difficulty;

  /// A known-correct solving sequence, derived directly from how the
  /// level was scrambled. This is always valid (see [LevelGenerator]
  /// doc comment) and is used as the ground truth for star rating and as
  /// a guaranteed fallback if the runtime solver's node budget is ever
  /// exceeded on a very large board.
  final List<Move> referenceSolution;

  const GeneratedLevel({
    required this.seed,
    required this.grid,
    required this.rows,
    required this.cols,
    required this.difficulty,
    required this.referenceSolution,
  });

  int get optimalMoveCount => referenceSolution.length;
}

/// Generates arrow-puzzle levels that are mathematically guaranteed to be
/// solvable, then (for small/medium boards) cross-checked against
/// [PuzzleSolver] to confirm the reference solution is at or near optimal.
///
/// ## The solvability guarantee, precisely
/// [PuzzleGrid.rotatedAround] adds a fixed +1 (mod 4) to a cell and its
/// orthogonal neighbours. That means the effect of any sequence of taps on
/// the final grid is a pure sum, mod 4, of per-cell tap counts — order
/// never matters, only how many times each cell was tapped, mod 4. So if
/// we scramble a level by starting from a solved grid and applying a
/// recorded sequence of taps, the exact inverse — tapping each cell
/// `(4 - timesTapped) mod 4` more times, in *any* order — always returns
/// the grid to solved. That is a constructive proof of solvability that
/// holds regardless of board size, which is what lets us safely generate
/// levels far larger than [PuzzleSolver] could ever brute-force. No
/// generated level can ever be unsolvable.
abstract final class LevelGenerator {
  /// Generates a level from [seed], so the exact same level can be
  /// reproduced later (used for Daily Challenge and for sharing a level
  /// code with another player).
  static GeneratedLevel generate({
    required int seed,
    required int rows,
    required int cols,
    required Difficulty difficulty,
  }) {
    final random = Random(seed);
    final scrambleSteps = _scrambleStepsFor(difficulty, rows, cols);

    var grid = PuzzleGrid.uniform(rows, cols);
    final tapCounts = <int, int>{}; // cellIndex -> times tapped, for undo
    Move? lastMove;

    var applied = 0;
    var guardIterations = 0;
    // We avoid tapping the same cell twice consecutively while scrambling
    // purely so the resulting level "looks" well mixed rather than
    // clustering moves on one tile; it has no bearing on solvability.
    while (applied < scrambleSteps && guardIterations < scrambleSteps * 20) {
      guardIterations++;
      final row = random.nextInt(rows);
      final col = random.nextInt(cols);
      final move = Move(row, col);
      if (lastMove == move) continue;

      grid = PuzzleEngine.apply(grid, move);
      final idx = row * cols + col;
      tapCounts[idx] = ((tapCounts[idx] ?? 0) + 1) % 4;
      lastMove = move;
      applied++;
    }

    // Degenerate levels (net-zero scramble, i.e. still solved) are
    // rejected and regenerated with a perturbed seed — this can only
    // happen on extremely small boards with very few scramble steps.
    if (grid.isSolved) {
      return generate(
        seed: seed + 104729, // large prime offset keeps sequences distinct
        rows: rows,
        cols: cols,
        difficulty: difficulty,
      );
    }

    final referenceSolution = <Move>[
      for (final entry in tapCounts.entries)
        if (entry.value != 0)
          for (var i = 0; i < (4 - entry.value) % 4; i++)
            Move(entry.key ~/ cols, entry.key % cols),
    ];

    // Cross-check with the real solver on boards small enough for it to
    // finish quickly, and prefer its result if it finds something at
    // least as short (it searches for optimal length; our constructive
    // solution is correct but not always shortest).
    var finalSolution = referenceSolution;
    if (rows * cols <= 30) {
      final solved = PuzzleSolver.solve(
        grid,
        maxDepth: referenceSolution.length,
        nodeBudget: 250000,
      );
      if (solved.solved && solved.moves.length <= referenceSolution.length) {
        finalSolution = solved.moves;
      }
    }

    return GeneratedLevel(
      seed: seed,
      grid: grid,
      rows: rows,
      cols: cols,
      difficulty: difficulty,
      referenceSolution: finalSolution,
    );
  }

  /// Deterministic seed for the daily challenge, derived from a calendar
  /// date so every player on the same UTC day gets an identical puzzle.
  static int seedForDailyChallenge(DateTime utcDate) {
    final y = utcDate.year, m = utcDate.month, d = utcDate.day;
    return y * 10000 + m * 100 + d;
  }

  static int _scrambleStepsFor(Difficulty difficulty, int rows, int cols) {
    final cells = rows * cols;
    final base = switch (difficulty) {
      Difficulty.tutorial => 2,
      Difficulty.easy => (cells * 0.35).round(),
      Difficulty.medium => (cells * 0.6).round(),
      Difficulty.hard => (cells * 0.9).round(),
      Difficulty.expert => (cells * 1.3).round(),
      Difficulty.master => (cells * 1.8).round(),
    };
    return base.clamp(2, 400);
  }
}
