import 'package:collection/collection.dart';

import 'arrow_direction.dart';

/// Immutable representation of a board of arrows.
///
/// Internally the grid is stored as a flat list of rotation indices
/// (0..3) rather than a `List<List<ArrowDirection>>` — flat storage is
/// significantly cheaper to copy, hash and compare, which matters because
/// the solver and generator create thousands of grid instances per level.
class PuzzleGrid {
  final int rows;
  final int cols;

  /// Flat row-major list of rotation indices, length == rows*cols.
  final List<int> _cells;

  PuzzleGrid._(this.rows, this.cols, this._cells);

  /// Creates a grid where every cell points [direction] (defaults to up).
  factory PuzzleGrid.uniform(
    int rows,
    int cols, {
    ArrowDirection direction = ArrowDirection.up,
  }) {
    return PuzzleGrid._(
      rows,
      cols,
      List<int>.filled(rows * cols, direction.index),
    );
  }

  /// Creates a grid from an explicit row-major list of directions.
  factory PuzzleGrid.fromDirections(
    int rows,
    int cols,
    List<ArrowDirection> directions,
  ) {
    assert(directions.length == rows * cols);
    return PuzzleGrid._(rows, cols, directions.map((d) => d.index).toList());
  }

  /// Creates a grid from a compact string encoding, e.g. "0123..." where
  /// each character 0-3 is a rotation index read row-major. Used to load
  /// handcrafted levels from JSON without shipping large arrays.
  factory PuzzleGrid.fromCode(int rows, int cols, String code) {
    assert(code.length == rows * cols);
    return PuzzleGrid._(
      rows,
      cols,
      code.codeUnits.map((c) => c - 48).toList(growable: false),
    );
  }

  String toCode() => _cells.join();

  int indexOf(int row, int col) => row * cols + col;

  ArrowDirection at(int row, int col) =>
      ArrowDirection.fromIndex(_cells[indexOf(row, col)]);

  bool inBounds(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < cols;

  bool get isSolved {
    final first = _cells.first;
    for (final c in _cells) {
      if (c != first) return false;
    }
    return true;
  }

  /// Returns the (row, col) neighbours of [row],[col] that a tap on that
  /// cell affects: the cell itself plus its in-bounds orthogonal
  /// neighbours (a "plus" shape).
  List<(int, int)> affectedCoordinates(int row, int col) {
    final coords = <(int, int)>[(row, col)];
    const deltas = [(-1, 0), (1, 0), (0, -1), (0, 1)];
    for (final (dr, dc) in deltas) {
      final r = row + dr;
      final c = col + dc;
      if (inBounds(r, c)) coords.add((r, c));
    }
    return coords;
  }

  /// Returns a new grid with the plus-shape around [row],[col] rotated
  /// clockwise by [steps] quarter turns (default 1, i.e. a single tap).
  PuzzleGrid rotatedAround(int row, int col, {int steps = 1}) {
    final next = List<int>.of(_cells);
    for (final (r, c) in affectedCoordinates(row, col)) {
      final i = indexOf(r, c);
      final v = (next[i] + steps) % 4;
      next[i] = v < 0 ? v + 4 : v;
    }
    return PuzzleGrid._(rows, cols, next);
  }

  /// Number of cells not matching the majority (dominant) direction.
  /// Used by the solver heuristic and by difficulty scoring.
  int get misalignedCount {
    final counts = List<int>.filled(4, 0);
    for (final c in _cells) {
      counts[c]++;
    }
    final maxCount = counts.reduce((a, b) => a > b ? a : b);
    return _cells.length - maxCount;
  }

  List<ArrowDirection> toDirectionList() =>
      _cells.map(ArrowDirection.fromIndex).toList(growable: false);

  @override
  bool operator ==(Object other) =>
      other is PuzzleGrid &&
      other.rows == rows &&
      other.cols == cols &&
      const ListEquality<int>().equals(other._cells, _cells);

  @override
  int get hashCode => Object.hash(rows, cols, const ListEquality<int>().hash(_cells));

  @override
  String toString() => 'PuzzleGrid(${rows}x$cols, ${toCode()})';
}
