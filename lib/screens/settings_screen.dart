import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_scope.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'legal_screen.dart';

const _supportEmail = 'support@arrowtrace.app';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final app = AppScope.of(context, listen: false);
    final t = AppStrings.of(context);
    final current = AppLanguage.fromCode(app.settings.language);
    app.feedback.tap();
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                t.t('select_language'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final lang in AppLanguage.values)
              ListTile(
                title: Text(lang.label),
                trailing: lang == current
                    ? const Icon(Icons.check_rounded, color: AppColors.accent)
                    : null,
                onTap: () {
                  app.setLanguage(lang.code);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _rateUs(BuildContext context) async {
    final app = AppScope.of(context, listen: false);
    final t = AppStrings.of(context);
    app.feedback.tap();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var rating = 0;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(t.t('rate_title')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.t('rate_msg'), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        onPressed: () {
                          app.feedback.tap();
                          setState(() => rating = i);
                        },
                        icon: Icon(
                          i <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                          color: AppColors.streak,
                          size: 34,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(t.t('close')),
              ),
              ElevatedButton(
                onPressed: rating == 0
                    ? null
                    : () {
                        Navigator.of(dialogContext).pop();
                        _snack(context, t.t('rate_thanks'));
                      },
                child: Text(t.t('submit')),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _writeUs(BuildContext context) async {
    final app = AppScope.of(context, listen: false);
    final t = AppStrings.of(context);
    app.feedback.tap();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.t('write_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.t('write_msg')),
            const SizedBox(height: 10),
            SelectableText(
              _supportEmail,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t.t('close')),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: _supportEmail));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) _snack(context, t.t('copied'));
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(t.t('copy')),
          ),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context) async {
    final app = AppScope.of(context, listen: false);
    final t = AppStrings.of(context);
    app.feedback.tap();
    _snack(context, t.t('restoring'));
    final restored = await app.restorePurchases();
    if (!context.mounted) return;
    _snack(context, restored ? t.t('restore_done') : t.t('restore_none'));
  }

  void _openLegal(BuildContext context, {required bool privacy}) {
    final t = AppStrings.of(context);
    AppScope.of(context, listen: false).feedback.tap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalScreen(
          title: t.t(privacy ? 'privacy_title' : 'terms_title'),
          body: privacy ? LegalScreen.privacyBody : LegalScreen.termsBody,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.settings;
    final t = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.t('settings'))),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _Group(
              children: [
                _ActionRow(
                  icon: Icons.language_rounded,
                  label: t.t('language'),
                  trailing: Text(
                    AppLanguage.fromCode(s.language).label,
                    style: TextStyle(color: AppSurfaces.of(context).subtle),
                  ),
                  onTap: () => _pickLanguage(context),
                ),
                _ToggleRow(
                  icon: Icons.vibration_rounded,
                  label: t.t('vibrations'),
                  value: s.vibrations,
                  onChanged: app.setVibrations,
                ),
                _ToggleRow(
                  icon: Icons.volume_up_rounded,
                  label: t.t('sounds'),
                  value: s.sounds,
                  onChanged: (v) {
                    app.setSounds(v);
                    if (v) app.feedback.tap();
                  },
                ),
                _ToggleRow(
                  icon: Icons.dark_mode_rounded,
                  label: t.t('dark_mode'),
                  value: s.darkMode,
                  onChanged: app.setDarkMode,
                ),
              ],
            ),
            _Group(
              children: [
                _ToggleRow(
                  icon: Icons.link_rounded,
                  label: t.t('account_connection'),
                  value: s.accountConnected,
                  onChanged: app.setAccountConnected,
                ),
              ],
            ),
            _Group(
              children: [
                _ToggleRow(
                  icon: Icons.block_rounded,
                  label: t.t('remove_ads'),
                  value: s.removeAds,
                  onChanged: app.setRemoveAds,
                ),
                _ActionRow(
                  icon: Icons.restore_rounded,
                  label: t.t('restore_purchases'),
                  onTap: () => _restore(context),
                ),
              ],
            ),
            _Group(
              children: [
                _ActionRow(
                  icon: Icons.star_rounded,
                  label: t.t('rate_us'),
                  onTap: () => _rateUs(context),
                ),
                _ActionRow(
                  icon: Icons.mail_outline_rounded,
                  label: t.t('write_us'),
                  onTap: () => _writeUs(context),
                ),
              ],
            ),
            _Group(
              children: [
                _ActionRow(
                  icon: Icons.privacy_tip_outlined,
                  label: t.t('privacy'),
                  onTap: () => _openLegal(context, privacy: true),
                ),
                _ActionRow(
                  icon: Icons.description_outlined,
                  label: t.t('terms'),
                  onTap: () => _openLegal(context, privacy: false),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(current: NavTab.settings),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 12,
                    color: AppSurfaces.of(
                      context,
                    ).subtle.withValues(alpha: 0.15),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accent),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppSurfaces.of(context).text,
        ),
      ),
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accent),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppSurfaces.of(context).text,
        ),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: AppSurfaces.of(context).subtle,
          ),
      onTap: onTap,
    );
  }
}
