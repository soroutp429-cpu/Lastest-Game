import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../levels/application/level_catalog.dart';
import '../../levels/domain/level.dart';
import '../application/game_controller.dart';
import '../domain/game_state.dart';
import 'widgets/puzzle_board.dart';

class GameScreen extends ConsumerStatefulWidget {
  final PlayableLevel level;
  const GameScreen({super.key, required this.level});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final ConfettiController _confetti;
  final GlobalKey<PuzzleBoardState> _boardKey = GlobalKey();
  GameStatus _lastStatus = GameStatus.playing;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider(widget.level));
    final controller = ref.read(gameControllerProvider(widget.level).notifier);

    if (state.status == GameStatus.solved && _lastStatus != GameStatus.solved) {
      _confetti.play();
      HapticFeedback.mediumImpact();
      WidgetsBinding.instance.addPostFrameCallback((_) => _showVictoryDialog(state));
    }
    _lastStatus = state.status;

    return Scaffold(
      appBar: AppBar(
        title: Text('Level ${widget.level.number}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Restart',
            onPressed: () {
              HapticFeedback.selectionClick();
              controller.restart();
            },
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _Hud(state: state, formatTime: _formatTime),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: PuzzleBoard(
                        key: _boardKey,
                        grid: state.grid,
                        hintedCell: state.hintedCell,
                        solved: state.status == GameStatus.solved,
                        onTapCell: (r, c) {
                          HapticFeedback.lightImpact();
                          controller.tap(r, c);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Controls(
                    canUndo: state.canUndo,
                    onUndo: () {
                      HapticFeedback.selectionClick();
                      controller.undo();
                    },
                    onHint: () {
                      HapticFeedback.selectionClick();
                      controller.requestHint();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirection: pi / 2,
              maxBlastForce: 12,
              minBlastForce: 6,
              numberOfParticles: 24,
              gravity: 0.25,
              colors: const [
                AppColors.violet,
                AppColors.mint,
                AppColors.amber,
                AppColors.coral,
                AppColors.sky,
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showVictoryDialog(GameState state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _VictoryDialog(
        state: state,
        onNext: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => GameScreen(
                level: LevelCatalog.levelFor(widget.level.number + 1),
              ),
            ),
          );
        },
        onExit: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  final GameState state;
  final String Function(int) formatTime;
  const _Hud({required this.state, required this.formatTime});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StatChip(icon: Icons.touch_app_rounded, label: '${state.moveCount}'),
        _StatChip(icon: Icons.timer_outlined, label: formatTime(state.elapsedSeconds)),
        _StatChip(icon: Icons.lightbulb_outline_rounded, label: '${state.hintsUsed}'),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onHint;
  const _Controls({required this.canUndo, required this.onUndo, required this.onHint});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: canUndo ? onUndo : null,
            icon: const Icon(Icons.undo_rounded),
            label: const Text('Undo'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: FilledButton.icon(
            onPressed: onHint,
            icon: const Icon(Icons.lightbulb_rounded),
            label: const Text('Hint'),
          ),
        ),
      ],
    );
  }
}

class _VictoryDialog extends StatelessWidget {
  final GameState state;
  final VoidCallback onNext;
  final VoidCallback onExit;
  const _VictoryDialog({required this.state, required this.onNext, required this.onExit});

  @override
  Widget build(BuildContext context) {
    final stars = state.stars;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Level Complete!',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final filled = i < stars;
                return Icon(
                  filled ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: filled ? AppColors.amber : Colors.grey,
                  size: 40,
                );
              }),
            ),
            const SizedBox(height: 20),
            Text('${state.moveCount} moves · optimal was ${state.level.optimalMoveCount}'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: onExit, child: const Text('Levels')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(onPressed: onNext, child: const Text('Next')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
