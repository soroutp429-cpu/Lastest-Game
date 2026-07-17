import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/core/engine/level_generator.dart';
import 'package:arrow_flow/core/engine/puzzle_engine.dart';
import 'package:arrow_flow/core/engine/puzzle_grid.dart';
import 'package:arrow_flow/core/engine/puzzle_solver.dart';

void main() {
  group('PuzzleSolver', () {
    test('an already-solved grid solves with zero moves', () {
      final grid = PuzzleGrid.uniform(4, 4);
      final result = PuzzleSolver.solve(grid);
      expect(result.solved, isTrue);
      expect(result.moves, isEmpty);
    });

    test('solves a 1-move scramble in exactly 1 move', () {
      final grid = PuzzleGrid.uniform(3, 3).rotatedAround(1, 1);
      final result = PuzzleSolver.solve(grid, maxDepth: 6);
      expect(result.solved, isTrue);
      expect(result.moves.length, 1);
      final resolved = PuzzleEngine.applyAll(grid, result.moves);
      expect(resolved.isSolved, isTrue);
    });

    test('solution returned by solver always actually solves the grid', () {
      final grid = PuzzleGrid.uniform(3, 3)
          .rotatedAround(0, 0)
          .rotatedAround(1, 1)
          .rotatedAround(2, 2);
      final result = PuzzleSolver.solve(grid, maxDepth: 10);
      expect(result.solved, isTrue);
      final resolved = PuzzleEngine.applyAll(grid, result.moves);
      expect(resolved.isSolved, isTrue);
    });
  });

  group('LevelGenerator', () {
    test('generated levels are never already solved', () {
      for (var seed = 0; seed < 20; seed++) {
        final level = LevelGenerator.generate(
          seed: seed,
          rows: 4,
          cols: 4,
          difficulty: Difficulty.medium,
        );
        expect(level.grid.isSolved, isFalse, reason: 'seed $seed produced a solved grid');
      }
    });

    test('reference solution always solves the generated grid', () {
      for (var seed = 0; seed < 20; seed++) {
        final level = LevelGenerator.generate(
          seed: seed,
          rows: 5,
          cols: 5,
          difficulty: Difficulty.hard,
        );
        final resolved =
            PuzzleEngine.applyAll(level.grid, level.referenceSolution);
        expect(
          resolved.isSolved,
          isTrue,
          reason: 'seed $seed reference solution failed to solve the level',
        );
      }
    });

    test('generation is deterministic for a given seed', () {
      final a = LevelGenerator.generate(
        seed: 42,
        rows: 5,
        cols: 5,
        difficulty: Difficulty.medium,
      );
      final b = LevelGenerator.generate(
        seed: 42,
        rows: 5,
        cols: 5,
        difficulty: Difficulty.medium,
      );
      expect(a.grid, equals(b.grid));
      expect(a.referenceSolution, equals(b.referenceSolution));
    });

    test('daily challenge seed is stable for the same UTC date', () {
      final date = DateTime.utc(2026, 7, 16);
      final seedA = LevelGenerator.seedForDailyChallenge(date);
      final seedB = LevelGenerator.seedForDailyChallenge(DateTime.utc(2026, 7, 16, 23, 59));
      expect(seedA, seedB);
    });

    test('large boards (7x8, near max campaign size) still generate a verified-solvable level', () {
      final level = LevelGenerator.generate(
        seed: 7,
        rows: 7,
        cols: 8,
        difficulty: Difficulty.expert,
      );
      final resolved = PuzzleEngine.applyAll(level.grid, level.referenceSolution);
      expect(resolved.isSolved, isTrue);
    });
  });
}
