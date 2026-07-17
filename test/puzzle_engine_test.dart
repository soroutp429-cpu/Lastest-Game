import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/core/engine/arrow_direction.dart';
import 'package:arrow_flow/core/engine/move.dart';
import 'package:arrow_flow/core/engine/puzzle_engine.dart';
import 'package:arrow_flow/core/engine/puzzle_grid.dart';

void main() {
  group('PuzzleGrid', () {
    test('uniform grid starts solved', () {
      final grid = PuzzleGrid.uniform(4, 4);
      expect(grid.isSolved, isTrue);
    });

    test('rotatedAround rotates centre cell and orthogonal neighbours only', () {
      final grid = PuzzleGrid.uniform(3, 3);
      final rotated = grid.rotatedAround(1, 1);

      expect(rotated.at(1, 1), ArrowDirection.right);
      expect(rotated.at(0, 1), ArrowDirection.right);
      expect(rotated.at(2, 1), ArrowDirection.right);
      expect(rotated.at(1, 0), ArrowDirection.right);
      expect(rotated.at(1, 2), ArrowDirection.right);

      // Corners are untouched by a centre tap.
      expect(rotated.at(0, 0), ArrowDirection.up);
      expect(rotated.at(0, 2), ArrowDirection.up);
      expect(rotated.at(2, 0), ArrowDirection.up);
      expect(rotated.at(2, 2), ArrowDirection.up);
    });

    test('edge and corner taps only affect in-bounds neighbours', () {
      final grid = PuzzleGrid.uniform(3, 3);
      final rotated = grid.rotatedAround(0, 0);
      // Corner tap affects itself + right + down = 3 cells.
      var changed = 0;
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          if (rotated.at(r, c) != ArrowDirection.up) changed++;
        }
      }
      expect(changed, 3);
    });

    test('four taps on the same cell is a no-op', () {
      var grid = PuzzleGrid.uniform(5, 5);
      final original = grid;
      for (var i = 0; i < 4; i++) {
        grid = grid.rotatedAround(2, 2);
      }
      expect(grid, equals(original));
    });

    test('order of moves does not affect the resulting grid (commutativity)', () {
      final start = PuzzleGrid.uniform(4, 4);
      final a = start.rotatedAround(0, 0).rotatedAround(2, 2).rotatedAround(1, 1);
      final b = start.rotatedAround(1, 1).rotatedAround(2, 2).rotatedAround(0, 0);
      expect(a, equals(b));
    });

    test('fromCode / toCode round-trip', () {
      final grid = PuzzleGrid.uniform(2, 2).rotatedAround(0, 0);
      final code = grid.toCode();
      final restored = PuzzleGrid.fromCode(2, 2, code);
      expect(restored, equals(grid));
    });
  });

  group('PuzzleEngine', () {
    test('applyAll composes moves in order', () {
      final grid = PuzzleGrid.uniform(3, 3);
      final result = PuzzleEngine.applyAll(grid, [Move(1, 1), Move(0, 0)]);
      final expected = grid.rotatedAround(1, 1).rotatedAround(0, 0);
      expect(result, equals(expected));
    });

    test('legalMoves enumerates every cell exactly once', () {
      final moves = PuzzleEngine.legalMoves(3, 4);
      expect(moves.length, 12);
      expect(moves.toSet().length, 12);
    });

    test('isSolved matches PuzzleGrid.isSolved', () {
      final grid = PuzzleGrid.uniform(3, 3).rotatedAround(0, 0);
      expect(PuzzleEngine.isSolved(grid), grid.isSolved);
    });
  });
}
