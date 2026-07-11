import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/app_scope.dart';
import '../app/app_state.dart';
import '../l10n/app_strings.dart';
import '../models/game_mode.dart';
import '../models/player_progress.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'game_screen.dart';

class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({super.key});

  void _play(BuildContext context, GameConfig config) {
    AppScope.of(context, listen: false).feedback.tap();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(config: config)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final surfaces = AppSurfaces.of(context);
    final t = AppStrings.of(context);
    final now = DateTime.now();
    final today = PlayerProgress.dateOnly(now);
    final doneToday = app.progress.isChallengeDone(today);
    final weeklyDone = app.isWeeklyDone(now);
    final specialDone = app.isSpecialDone(now);

    final nextMonday = AppState.weekStart(now).add(const Duration(days: 7));
    final daysLeft = nextMonday.difference(today).inDays;

    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final completedThisMonth = app.progress.completedChallengeDays
        .where((d) => d.year == now.year && d.month == now.month)
        .length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.end.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.end,
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  t.t('challenges'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: surfaces.text,
                  ),
                ),
              ),
              Center(
                child: Text(
                  '🔥 ${t.p('streak_days', {'n': app.progress.streak})}',
                  style: TextStyle(fontSize: 14, color: surfaces.subtle),
                ),
              ),
              const SizedBox(height: 20),

              _ChallengeCard(
                icon: Icons.today_rounded,
                color: AppColors.accent,
                title: t.t('daily_challenge'),
                subtitle: doneToday ? t.t('daily_sub_done') : t.t('daily_sub'),
                done: doneToday,
                onPlay: () => _play(context, const GameConfig(mode: GameMode.daily)),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                icon: Icons.calendar_view_week_rounded,
                color: AppColors.start,
                title: t.t('weekly_challenge'),
                subtitle: weeklyDone
                    ? t.p('weekly_sub_done', {'n': daysLeft})
                    : t.p('weekly_sub', {'n': daysLeft}),
                done: weeklyDone,
                onPlay: () => _play(context, const GameConfig(mode: GameMode.weekly)),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                icon: Icons.auto_awesome_rounded,
                color: AppColors.streak,
                badge: t.t('event'),
                title: t.t('special_event'),
                subtitle: specialDone
                    ? t.p('special_sub_done', {'n': daysLeft})
                    : t.p('special_sub', {'n': daysLeft}),
                done: specialDone,
                onPlay: () => _play(context, const GameConfig(mode: GameMode.special)),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                icon: Icons.all_inclusive_rounded,
                color: AppColors.accent,
                title: t.t('endless'),
                subtitle: t.p('endless_sub', {'n': app.bestEndless}),
                onPlay: () => _play(context, const GameConfig(mode: GameMode.endless)),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                icon: Icons.timer_outlined,
                color: AppColors.end,
                title: t.t('time_attack'),
                subtitle: t.p('time_attack_sub', {'n': app.bestTimeAttack}),
                onPlay: () => _play(context, const GameConfig(mode: GameMode.timeAttack)),
              ),

              const SizedBox(height: 20),
              _ProgressCard(
                progress: completedThisMonth / daysInMonth,
                completed: completedThisMonth,
                total: daysInMonth,
              ),
              const SizedBox(height: 16),
              _CalendarCard(
                month: now,
                today: today,
                completed: app.progress.completedChallengeDays,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.challenge),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onPlay,
    this.done = false,
    this.badge,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onPlay;
  final bool done;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onPlay,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: surfaces.text,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.streak,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: surfaces.subtle),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (done)
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.start, size: 30)
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Play',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.completed,
    required this.total,
  });

  final double progress;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.of(context).t('daily_goal_month'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: surfaces.text,
                  ),
                ),
                Text(
                  '$completed / $total',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 12,
                backgroundColor: surfaces.subtle.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.month,
    required this.today,
    required this.completed,
  });

  final DateTime month;
  final DateTime today;
  final Set<DateTime> completed;

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = first.weekday - 1;
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final cells = <Widget>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      cells.add(_DayCell(
        day: day,
        isToday: date == today,
        isDone: completed.contains(date),
      ));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(month),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: surfaces.text,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final w in weekdayLabels)
                  Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: surfaces.subtle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: cells,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isDone,
  });

  final int day;
  final bool isToday;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    final Color bg;
    final Color fg;
    if (isDone) {
      bg = AppColors.accent;
      fg = Colors.white;
    } else if (isToday) {
      bg = AppColors.accent.withValues(alpha: 0.15);
      fg = AppColors.accent;
    } else {
      bg = Colors.transparent;
      fg = surfaces.text;
    }
    return Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isToday && !isDone
            ? Border.all(color: AppColors.accent, width: 1.5)
            : null,
      ),
      alignment: Alignment.center,
      child: isDone
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
          : Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                color: fg,
              ),
            ),
    );
  }
}
