import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../l10n/app_strings.dart';
import '../models/game_mode.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/stat_cards.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final surfaces = AppSurfaces.of(context);
    final t = AppStrings.of(context);
    final level = app.currentLevelNumber;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StreakPill(streak: app.progress.streak),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: HomeInfoCard(
                              title: t.t('leagues'),
                              subtitle: t.t('compete_now'),
                              icon: Icons.shield_rounded,
                              iconColor: AppColors.accent,
                              showDot: true,
                              onPlay: () => Navigator.of(
                                context,
                              ).pushReplacementNamed('/challenge'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: HomeInfoCard(
                              title: t.t('challenge'),
                              subtitle: _todayLabel(),
                              icon: Icons.emoji_events_rounded,
                              iconColor: AppColors.end,
                              onPlay: () => Navigator.of(
                                context,
                              ).pushReplacementNamed('/challenge'),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      _Logo(surfaces: surfaces),
                      const SizedBox(height: 14),
                      Text(
                        t.t('level'),
                        style: TextStyle(fontSize: 15, color: surfaces.subtle),
                      ),
                      Text(
                        '$level',
                        style: TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.w900,
                          color: surfaces.text,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            app.feedback.tap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const GameScreen(config: GameConfig.progression()),
                              ),
                            );
                          },
                          child: Text(t.t('play')),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.home),
    );
  }

  static String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[now.month - 1]} ${now.day}';
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.surfaces});
  final AppSurfaces surfaces;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.change_history_rounded,
            color: AppColors.accent,
            size: 40,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Arrows',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: surfaces.text,
          ),
        ),
      ],
    );
  }
}
