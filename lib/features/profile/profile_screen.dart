import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/wallet/wallet_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, LocaleController locale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale.t('logout_confirm_title')),
        content: Text(locale.t('logout_confirm_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(locale.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(locale.t('confirm')),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthController>().logout();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final theme = context.watch<ThemeController>();
    final locale = context.watch<LocaleController>();
    final wallet = context.watch<WalletController>();
    final t = locale.t;
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(t('profile_title'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.orange.withValues(alpha: 0.15),
                  child: const Icon(Icons.person_rounded, size: 44, color: AppColors.orange),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.fullName ?? '',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${user?.countryCode ?? ''} ${user?.phone ?? ''}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(t('dark_mode')),
                  secondary: const Icon(Icons.dark_mode_rounded),
                  value: theme.isDark,
                  onChanged: theme.setDark,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(t('scanner_setting')),
                  secondary: const Icon(Icons.qr_code_scanner_rounded),
                  value: wallet.isScannerEnabled,
                  onChanged: wallet.setScannerEnabled,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(t('language_setting')),
                  trailing: SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(value: AppLanguage.fr, label: Text('FR')),
                      ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                    ],
                    selected: {locale.language},
                    onSelectionChanged: (selection) => locale.setLanguage(selection.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context, locale),
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: Text(t('logout'), style: const TextStyle(color: AppColors.danger)),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(t('app_version'), style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
