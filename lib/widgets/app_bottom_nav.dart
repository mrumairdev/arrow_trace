import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

enum NavTab { home, challenge, collection, settings }

extension _NavRoute on NavTab {
  String get route => switch (this) {
    NavTab.home => '/',
    NavTab.challenge => '/challenge',
    NavTab.collection => '/collection',
    NavTab.settings => '/settings',
  };
}

/// Shared bottom navigation bar. Tapping a tab replaces the current screen so
/// the four primary destinations feel like siblings, not a growing stack.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current});

  final NavTab current;

  void _go(BuildContext context, NavTab tab) {
    if (tab == current) return;
    Navigator.of(context).pushReplacementNamed(tab.route);
  }

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    final t = AppStrings.of(context);
    return Container(
      decoration: BoxDecoration(
        color: surfaces.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: t.t('home'),
                selected: current == NavTab.home,
                onTap: () => _go(context, NavTab.home),
              ),
              _NavItem(
                icon: Icons.emoji_events_rounded,
                label: t.t('challenge'),
                selected: current == NavTab.challenge,
                showDot: true,
                onTap: () => _go(context, NavTab.challenge),
              ),
              _NavItem(
                icon: Icons.grid_view_rounded,
                label: t.t('collection'),
                selected: current == NavTab.collection,
                onTap: () => _go(context, NavTab.collection),
              ),
              _NavItem(
                icon: Icons.settings_rounded,
                label: t.t('settings'),
                selected: current == NavTab.settings,
                onTap: () => _go(context, NavTab.settings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppSurfaces.of(context).subtle;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 26),
                if (showDot)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.heart,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
