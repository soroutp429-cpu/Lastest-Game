/// The four possible orientations of an arrow tile.
///
/// Stored as a simple 0..3 rotation index internally so the engine can do
/// pure modular arithmetic (see [PuzzleEngine]) instead of switching on
/// enum values. `index` below is intentionally the enum's own Dart index,
/// which is guaranteed to be 0,1,2,3 in declaration order.
enum ArrowDirection {
  up,
  right,
  down,
  left;

  /// Rotates this direction clockwise by [steps] quarter turns (mod 4).
  ArrowDirection rotatedBy(int steps) {
    final next = (index + steps) % 4;
    return ArrowDirection.values[next < 0 ? next + 4 : next];
  }

  /// Convenience for a single clockwise quarter turn.
  ArrowDirection get rotatedClockwise => rotatedBy(1);

  /// Angle in radians used by the presentation layer to rotate the arrow
  /// glyph. 0 = pointing up.
  double get angleRadians => (index * 3.14159265358979323846) / 2;

  static ArrowDirection fromIndex(int i) => ArrowDirection.values[i % 4];
}
