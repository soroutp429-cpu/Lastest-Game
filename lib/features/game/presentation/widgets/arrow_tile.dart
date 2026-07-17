import 'package:flutter/material.dart';

import '../../../../core/engine/arrow_direction.dart';
import '../../../../core/theme/app_colors.dart';

/// A single tappable arrow cell. Rotation is animated with an
/// [AnimatedRotation] driven purely by the direction's angle, so rapid
/// consecutive taps queue smoothly instead of snapping.
class ArrowTile extends StatelessWidget {
  final ArrowDirection direction;
  final bool isHinted;
  final bool justSolved;
  final VoidCallback onTap;

  const ArrowTile({
    super.key,
    required this.direction,
    required this.onTap,
    this.isHinted = false,
    this.justSolved = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark ? AppColors.darkSurfaceAlt : Colors.white;
    final borderColor = isHinted
        ? AppColors.amber
        : (isDark ? Colors.white12 : Colors.black12);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isHinted ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppColors.violet)
                  .withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
            if (isHinted)
              BoxShadow(
                color: AppColors.amber.withValues(alpha: 0.55),
                blurRadius: 14,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Center(
          child: AnimatedRotation(
            turns: direction.index / 4,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Icon(
              Icons.north_rounded,
              size: 28,
              color: justSolved ? AppColors.mint : scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
