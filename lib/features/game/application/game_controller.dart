import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/move.dart';
import '../../../core/engine/puzzle_engine.dart';
import '../../../core/engine/puzzle_solver.dart';
import '../../levels/domain/level.dart';
import '../domain/game_state.dart';

/// One controller instance per level attempt, created fresh via
/// `.autoDispose.family` so leaving the game screen releases all state
/// (including the ticking timer) instead of leaking providers across
/// sessions.
final gameControllerProvider = StateNotifierProvider.autoDispose
    .family<GameController, GameState, PlayableLevel>(
  (ref, level) => GameController(level),
);

class GameController extends StateNotifier<GameState> {
  GameController(PlayableLevel level) : super(GameState.initial(level)) {
    _startTimer();
  }

  Timer? _timer;

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status == GameStatus.playing) {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });
  }

  /// Handles a tap on cell ([row], [col]).
  void tap(int row, int col) {
    if (state.status != GameStatus.playing) return;

    final nextGrid = PuzzleEngine.apply(state.grid, Move(row, col));
    final solved = PuzzleEngine.isSolved(nextGrid);

    state = state.copyWith(
      grid: nextGrid,
      history: [...state.history, state.grid],
      moveCount: state.moveCount + 1,
      status: solved ? GameStatus.solved : GameStatus.playing,
      clearHint: true,
    );

    if (solved) _timer?.cancel();
  }

  void undo() {
    if (!state.canUndo || state.status != GameStatus.playing) return;
    final newHistory = List.of(state.history);
    final previous = newHistory.removeLast();
    state = state.copyWith(
      grid: previous,
      history: newHistory,
      moveCount: (state.moveCount - 1).clamp(0, 1 << 30),
      clearHint: true,
    );
  }

  void restart() {
    _timer?.cancel();
    state = GameState.initial(state.level);
    _startTimer();
  }

  /// Reveals the next optimal move as a highlighted cell rather than
  /// applying it automatically — players still make the tap themselves,
  /// which keeps hints feeling like a nudge rather than autopilot.
  Future<void> requestHint() async {
    if (state.status != GameStatus.playing) return;
    final move = await Future(
      () => PuzzleSolver.nextHint(state.grid, nodeBudget: 250000),
    );
    if (move == null) return;
    state = state.copyWith(
      hintsUsed: state.hintsUsed + 1,
      hintedCell: (move.row, move.col),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
