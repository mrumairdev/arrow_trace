import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Displays remaining lives as filled/empty hearts.
class HeartsRow extends StatelessWidget {
  const HeartsRow({super.key, required this.lives, required this.maxLives});

  final int lives;
  final int maxLives;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < maxLives; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              i < lives ? Icons.favorite : Icons.favorite_border,
              color: i < lives
                  ? AppColors.heart
                  : AppColors.heart.withValues(alpha: 0.35),
              size: 26,
            ),
          ),
      ],
    );
  }
}
