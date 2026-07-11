import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../game/level_generator.dart';
import '../l10n/app_strings.dart';
import '../models/game_mode.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'game_screen.dart';

/// The "Collection" tab: an endless ladder of levels showing which are cleared,
/// which is current, and which are still locked. Cleared and current levels are
/// tappable to replay (practice), and difficulty rises as the numbers climb.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Color _difficultyColor(Difficulty d) => switch (d) {
    Difficulty.easy => AppColors.start,
    Difficulty.medium => AppColors.end,
    Difficulty.hard => AppColors.heart,
  };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final surfaces = AppSurfaces.of(context);
    final t = AppStrings.of(context);
    final current = app.currentLevelNumber;
    // Show a healthy window ahead of the player's progress.
    final total = math.max(60, ((current + 12) / 3).ceil() * 3);

    return Scaffold(
      appBar: AppBar(title: Text(t.t('collection'))),
      body: SafeArea(
        bottom: false,
        child: GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.9,
          ),
          itemCount: total,
          itemBuilder: (context, i) {
            final number = i + 1;
            final isCleared = number < current;
            final isCurrent = number == current;
            final isLocked = number > current;
            final difficulty = specForNumber(number).difficulty;
            final accent = _difficultyColor(difficulty);

            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: isLocked
                  ? null
                  : () {
                      app.feedback.tap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GameScreen(
                            config: GameConfig(
                              mode: GameMode.practice,
                              fixedNumber: number,
                            ),
                          ),
                        ),
                      );
                    },
              child: Container(
                decoration: BoxDecoration(
                  color: surfaces.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.accent
                        : (isCleared
                              ? accent.withValues(alpha: 0.5)
                              : surfaces.subtle.withValues(alpha: 0.2)),
                    width: isCurrent ? 2.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isCleared
                          ? Icons.check_circle_rounded
                          : (isCurrent
                                ? Icons.play_circle_fill_rounded
                                : Icons.lock_outline_rounded),
                      color: isCleared
                          ? AppColors.start
                          : (isCurrent ? AppColors.accent : surfaces.subtle),
                      size: 30,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${t.t('level')} $number',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isLocked ? surfaces.subtle : surfaces.text,
                      ),
                    ),
                    Text(
                      t.t(difficulty.name),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: accent.withValues(alpha: isLocked ? 0.5 : 1),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.collection),
    );
  }
}
