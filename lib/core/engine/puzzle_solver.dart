import 'move.dart';
import 'puzzle_engine.dart';
import 'puzzle_grid.dart';

/// Result of a solve attempt.
class SolveResult {
  final bool solved;
  final List<Move> moves;
  final int nodesExplored;

  const SolveResult(this.solved, this.moves, this.nodesExplored);

  static const SolveResult unsolvedBudgetExceeded = SolveResult(false, [], 0);
}

/// Internal mutable counter threaded through the recursive search so we
/// can bail out cleanly once the node budget is spent, without relying on
/// exceptions (which are comparatively expensive in a hot recursive loop).
class _Budget {
  final int limit;
  int spent = 0;
  _Budget(this.limit);
  bool get exceeded => spent >= limit;
}

/// An IDA* (iterative-deepening A*) solver for [PuzzleGrid].
///
/// ### Why IDA* and not plain BFS
/// A board of R*C cells has 4^(R*C) possible states. Even a small 5x5
/// board has 4^25 ~= 1.1 * 10^15 states -- far too many for breadth-first
/// search to hold in memory. IDA* instead does repeated depth-limited
/// depth-first search, using only O(depth) memory, guided by an
/// admissible heuristic so it still finds a *shortest* solution.
///
/// ### The heuristic
/// Each move changes at most 5 cells (itself + up to 4 neighbours), so
/// `ceil(misalignedCount / 5)` is a lower bound on the number of moves
/// still required to solve -- i.e. admissible, which guarantees IDA*
/// returns an optimal-length solution whenever it terminates within
/// budget.
///
/// ### Why this is enough for "no impossible levels"
/// Generated levels are separately guaranteed solvable *by construction*
/// (see `LevelGenerator`): every generated grid is reached by scrambling
/// forward from an already-solved grid, and the modular arithmetic in
/// [PuzzleGrid.rotatedAround] means that construction alone is a
/// mathematical proof of solvability -- independent of whether this search
/// finds the solution within its node/time budget. This solver is what
/// actually powers the in-game Hint button and the move-count star
/// rating; it is not load-bearing for "can this level be solved at all".
abstract final class PuzzleSolver {
  static const int _found = -1;
  static const int _noSolution = -2;
  static const int _budgetExceeded = -3;

  /// Attempts to find a shortest solution for [grid], exploring at most
  /// [nodeBudget] nodes and searching to at most [maxDepth] moves deep.
  /// Returns a result with `solved == false` if the budget runs out
  /// first -- callers should treat that as "unknown", not "unsolvable".
  static SolveResult solve(
    PuzzleGrid grid, {
    int maxDepth = 24,
    int nodeBudget = 400000,
  }) {
    if (PuzzleEngine.isSolved(grid)) {
      return const SolveResult(true, [], 1);
    }

    final moves = PuzzleEngine.legalMoves(grid.rows, grid.cols);
    final budget = _Budget(nodeBudget);
    var bound = _heuristic(grid);
    final path = <Move>[];

    while (bound <= maxDepth) {
      final result = _search(grid, 0, bound, moves, path, budget);
      if (result == _found) {
        return SolveResult(true, List.of(path), budget.spent);
      }
      if (result == _budgetExceeded) {
        return SolveResult(false, const [], budget.spent);
      }
      if (result == _noSolution) break;
      bound = result; // next f-cost threshold
    }
    return SolveResult(false, const [], budget.spent);
  }

  /// Returns just the next best move (first step of a shortest solution),
  /// used by the in-game Hint button.
  static Move? nextHint(
    PuzzleGrid grid, {
    int maxDepth = 24,
    int nodeBudget = 400000,
  }) {
    final result = solve(grid, maxDepth: maxDepth, nodeBudget: nodeBudget);
    if (!result.solved || result.moves.isEmpty) return null;
    return result.moves.first;
  }

  static int _heuristic(PuzzleGrid grid) => (grid.misalignedCount + 4) ~/ 5;

  /// Depth-limited DFS with an f-cost bound, per the standard IDA*
  /// algorithm. Returns [_found], [_noSolution], [_budgetExceeded], or the
  /// next f-cost bound to retry with.
  static int _search(
    PuzzleGrid grid,
    int g,
    int bound,
    List<Move> moves,
    List<Move> path,
    _Budget budget,
  ) {
    if (budget.exceeded) return _budgetExceeded;
    budget.spent++;

    final f = g + _heuristic(grid);
    if (f > bound) return f;
    if (PuzzleEngine.isSolved(grid)) return _found;

    var min = 1 << 30;
    for (final move in moves) {
      // Tapping the same cell twice in a row is never part of a shortest
      // solution (four taps on one cell == no-op), so pruning it cuts the
      // branching factor without losing optimality.
      if (path.isNotEmpty && path.last == move) continue;

      final next = PuzzleEngine.apply(grid, move);
      path.add(move);
      final t = _search(next, g + 1, bound, moves, path, budget);
      path.removeLast();

      if (t == _budgetExceeded) return _budgetExceeded;
      if (t == _found) return _found;
      if (t < min) min = t;
    }
    return min == 1 << 30 ? _noSolution : min;
  }
}
