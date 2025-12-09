import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/app_settings_provider.dart';
import '../../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final locale = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale.logout),
        content: Text('${locale.areYouSure} ${locale.logout.toLowerCase()}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(locale.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(locale.yes),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final authService = await ref.read(authServiceInitializedProvider.future);
        await authService.logout();
        ref.invalidate(currentUserProvider);
        if (context.mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${locale.error}: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = AppLocalizations.of(context);
    final currentLanguage = ref.watch(languageProvider);
    final isDarkMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.settings),
      ),
      body: Builder(
        builder: (context) {
          final screenWidth = MediaQuery.of(context).size.width;
          final padding = screenWidth < 360 ? 16.0 : 24.0;
          return ListView(
            padding: EdgeInsets.all(padding),
        children: [
          // Language Section
          Text(
            locale.language,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(locale.arabic),
                  trailing: Radio<String>(
                    value: AppConstants.languageArabic,
                    groupValue: currentLanguage,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(languageProvider.notifier).setLanguage(value);
                      }
                    },
                  ),
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(AppConstants.languageArabic);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(locale.english),
                  trailing: Radio<String>(
                    value: AppConstants.languageEnglish,
                    groupValue: currentLanguage,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(languageProvider.notifier).setLanguage(value);
                      }
                    },
                  ),
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(AppConstants.languageEnglish);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Theme Section
          Text(
            locale.theme,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.light_mode),
                  title: Text(locale.light),
                  trailing: Radio<bool>(
                    value: false,
                    groupValue: isDarkMode,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(themeProvider.notifier).setDarkMode(value);
                      }
                    },
                  ),
                  onTap: () {
                    ref.read(themeProvider.notifier).setDarkMode(false);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: Text(locale.dark),
                  trailing: Radio<bool>(
                    value: true,
                    groupValue: isDarkMode,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(themeProvider.notifier).setDarkMode(value);
                      }
                    },
                  ),
                  onTap: () {
                    ref.read(themeProvider.notifier).setDarkMode(true);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Logout Button
          Card(
            color: AppColors.error.withValues(alpha: 0.1),
            child: ListTile(
              leading: Icon(Icons.logout, color: AppColors.error),
              title: Text(
                locale.logout,
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => _handleLogout(context, ref),
            ),
          ),
        ],
          );
        },
      ),
    );
  }
}
