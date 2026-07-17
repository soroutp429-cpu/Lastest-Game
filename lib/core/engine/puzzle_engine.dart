import 'move.dart';
import 'puzzle_grid.dart';

/// The rules engine for Arrow Flow.
///
/// This class is deliberately pure and stateless: every method takes a
/// [PuzzleGrid] and returns a new one, with zero Flutter or platform
/// dependency. That separation is what lets [PuzzleGrid] and
/// [PuzzleEngine] be reused unchanged by the solver, the generator, and
/// unit tests without ever touching a widget tree.
abstract final class PuzzleEngine {
  /// Applies [move] to [grid] and returns the resulting grid.
  static PuzzleGrid apply(PuzzleGrid grid, Move move) =>
      grid.rotatedAround(move.row, move.col);

  /// Applies a sequence of moves in order.
  static PuzzleGrid applyAll(PuzzleGrid grid, Iterable<Move> moves) {
    var current = grid;
    for (final m in moves) {
      current = apply(current, m);
    }
    return current;
  }

  /// A level is solved when every arrow points the same direction.
  static bool isSolved(PuzzleGrid grid) => grid.isSolved;

  /// All legal moves for a grid of this size — i.e. every cell is
  /// tappable, so this is simply every coordinate.
  static List<Move> legalMoves(int rows, int cols) => [
        for (var r = 0; r < rows; r++)
          for (var c = 0; c < cols; c++) Move(r, c),
      ];
}
