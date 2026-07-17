import '../../../core/engine/move.dart';
import '../../../core/engine/puzzle_grid.dart';
import '../../levels/domain/level.dart';

enum GameStatus { playing, solved }

class GameState {
  final PlayableLevel level;
  final PuzzleGrid grid;
  final List<PuzzleGrid> history; // for undo, oldest first
  final int moveCount;
  final int hintsUsed;
  final GameStatus status;
  final int elapsedSeconds;
  final (int, int)? hintedCell;

  const GameState({
    required this.level,
    required this.grid,
    required this.history,
    required this.moveCount,
    required this.hintsUsed,
    required this.status,
    required this.elapsedSeconds,
    this.hintedCell,
  });

  factory GameState.initial(PlayableLevel level) => GameState(
        level: level,
        grid: level.initialGrid,
        history: const [],
        moveCount: 0,
        hintsUsed: 0,
        status: GameStatus.playing,
        elapsedSeconds: 0,
      );

  bool get canUndo => history.isNotEmpty;
  int get stars => level.starsForMoveCount(moveCount);

  GameState copyWith({
    PuzzleGrid? grid,
    List<PuzzleGrid>? history,
    int? moveCount,
    int? hintsUsed,
    GameStatus? status,
    int? elapsedSeconds,
    (int, int)? hintedCell,
    bool clearHint = false,
  }) {
    return GameState(
      level: level,
      grid: grid ?? this.grid,
      history: history ?? this.history,
      moveCount: moveCount ?? this.moveCount,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      status: status ?? this.status,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      hintedCell: clearHint ? null : (hintedCell ?? this.hintedCell),
    );
  }
}
