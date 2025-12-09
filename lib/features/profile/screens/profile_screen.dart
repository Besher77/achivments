import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/custom_text_field.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = AppLocalizations.of(context);
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.profile),
      ),
      body: currentUserAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final screenWidth = MediaQuery.of(context).size.width;
          final padding = screenWidth < 360 ? 16.0 : 24.0;
          final avatarRadius = screenWidth < 360 ? 50.0 : 60.0;
          
          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.person,
                    size: avatarRadius,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: screenWidth < 360 ? 16 : 24),
                
                // Full Name
                _buildInfoRow(context, locale.fullName, user.fullName),
                const SizedBox(height: 16),
                
                // Email
                _buildInfoRow(
                  context,
                  locale.email,
                  user.email ?? locale.optional,
                ),
                const SizedBox(height: 16),
                
                // Identity Number
                _buildInfoRow(context, locale.identityNumber, user.identityNumber),
                const SizedBox(height: 16),
                
                // Birthday
                _buildInfoRow(
                  context,
                  locale.birthday,
                  '${user.birthday.day}/${user.birthday.month}/${user.birthday.year}',
                ),
                const SizedBox(height: 32),
                
                // Edit Button
                OutlinedButton.icon(
                  onPressed: () {
                    // Simple edit for MVP - just show a dialog
                    _showEditDialog(context, ref, user);
                  },
                  icon: const Icon(Icons.edit),
                  label: Text(locale.edit),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('${locale.error}: $error'),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, dynamic user) {
    final locale = AppLocalizations.of(context);
    final fullNameController = TextEditingController(text: user.fullName);
    final emailController = TextEditingController(text: user.email ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(locale.edit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              label: locale.fullName,
              controller: fullNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: locale.email,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(locale.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final authService = await ref.read(authServiceInitializedProvider.future);
                await authService.updateProfile(
                  userId: user.id,
                  fullName: fullNameController.text.trim(),
                  email: emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                );
                ref.invalidate(currentUserProvider);
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(locale.success)),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('${locale.error}: $e')),
                  );
                }
              }
            },
            child: Text(locale.save),
          ),
        ],
      ),
    );
  }
}
