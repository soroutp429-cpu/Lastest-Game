/// A single tap on cell ([row], [col]). One [Move] always means exactly
/// one clockwise quarter-turn of the tapped cell and its orthogonal
/// neighbours — the fundamental, non-decomposable action a player can
/// take. Repeating the same tap composes naturally via the engine.
class Move {
  final int row;
  final int col;

  const Move(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is Move && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Move($row,$col)';

  Map<String, int> toJson() => {'r': row, 'c': col};

  factory Move.fromJson(Map<String, dynamic> json) =>
      Move(json['r'] as int, json['c'] as int);
}
