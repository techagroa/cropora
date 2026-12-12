import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services/app_settings_service.dart';
import '../../core/services/language_service.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/responsive_content.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isUpdatingOfflineMode = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Appearance', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ValueListenableBuilder<ThemeMode>(
                valueListenable: AppSettingsService.instance.themeMode,
                builder: (context, selectedMode, _) => RadioGroup<ThemeMode>(
                  groupValue: selectedMode,
                  onChanged: (value) {
                    if (value != null) _saveThemeMode(value);
                  },
                  child: Column(
                    children: [
                      for (final mode in ThemeMode.values)
                        RadioListTile<ThemeMode>(
                          title: Text(_themeModeLabel(mode)),
                          value: mode,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Offline data', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ValueListenableBuilder<bool>(
                valueListenable: AppSettingsService.instance.offlineMode,
                builder: (context, isOffline, _) => SwitchListTile.adaptive(
                  value: isOffline,
                  onChanged: _isUpdatingOfflineMode ? null : _setOfflineMode,
                  title: Text(isOffline ? 'Offline mode' : 'Online mode'),
                  subtitle: Text(
                    _isUpdatingOfflineMode
                        ? 'Updating connection preference...'
                        : 'Use cached marketplace and community data. '
                              'Changes made offline sync when you reconnect.',
                  ),
                  secondary: Icon(
                    isOffline ? Icons.cloud_off_outlined : Icons.cloud_outlined,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'Farm ledger and scan history are stored on this device. '
                'Marketplace and community data use Firestore offline caching.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 20),
            Text('Language', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ValueListenableBuilder<AppLanguage>(
                valueListenable: LanguageService.instance.currentLanguage,
                builder: (context, selectedLanguage, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final language in AppLanguage.values)
                        ChoiceChip(
                          label: Text(language.nativeLabel),
                          selected: selectedLanguage == language,
                          onSelected: (_) =>
                              LanguageService.instance.setLanguage(language),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: const Text('Farm ledger'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.ledger),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_none_outlined),
                    title: const Text('Notifications'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System default',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    try {
      await AppSettingsService.instance.setThemeMode(mode);
    } on StateError catch (error) {
      if (mounted) {
        _showError(error.message.toString());
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(error.message ?? 'Could not save theme setting.');
      }
    }
  }

  Future<void> _setOfflineMode(bool enabled) async {
    setState(() => _isUpdatingOfflineMode = true);
    try {
      await AppSettingsService.instance.setOfflineMode(enabled);
    } on FirebaseException catch (error) {
      if (mounted) {
        _showError(error.message ?? 'Could not update offline mode.');
      }
    } on StateError catch (error) {
      if (mounted) {
        _showError(error.message.toString());
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(error.message ?? 'Could not update offline mode.');
      }
    } finally {
      if (mounted) setState(() => _isUpdatingOfflineMode = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
