import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/engine/puzzle_grid.dart';
import '../../../../core/theme/app_colors.dart';
import 'arrow_tile.dart';

/// Renders a [PuzzleGrid] as a responsive, squared board that fits within
/// the available width regardless of row/column count, with a gentle
/// shake animation available for invalid-state feedback.
class PuzzleBoard extends StatefulWidget {
  final PuzzleGrid grid;
  final (int, int)? hintedCell;
  final bool solved;
  final void Function(int row, int col) onTapCell;

  const PuzzleBoard({
    super.key,
    required this.grid,
    required this.onTapCell,
    this.hintedCell,
    this.solved = false,
  });

  @override
  State<PuzzleBoard> createState() => PuzzleBoardState();
}

class PuzzleBoardState extends State<PuzzleBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  /// Public trigger used by the game screen on invalid actions (e.g.
  /// tapping while an end-of-level dialog is about to show).
  void shake() {
    _shakeController.forward(from: 0);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final dx = math.sin(t * math.pi * 6) * (1 - t) * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxSize = math.min(constraints.maxWidth, constraints.maxHeight);
          return Container(
            width: maxSize,
            height: maxSize,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? AppColors.boardGradientDark
                    : AppColors.boardGradientLight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.violet.withValues(alpha: isDark ? 0.25 : 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.grid.rows * widget.grid.cols,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.grid.cols,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final row = index ~/ widget.grid.cols;
                final col = index % widget.grid.cols;
                final isHinted = widget.hintedCell != null &&
                    widget.hintedCell!.$1 == row &&
                    widget.hintedCell!.$2 == col;
                return ArrowTile(
                  direction: widget.grid.at(row, col),
                  isHinted: isHinted,
                  justSolved: widget.solved,
                  onTap: () => widget.onTapCell(row, col),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
