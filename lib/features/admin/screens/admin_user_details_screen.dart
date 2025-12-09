import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/users_provider.dart';
import '../../../providers/achievements_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/firestore_service.dart';
import '../../../services/storage_service.dart';
import '../../../models/user_model.dart';
import '../../../models/achievement_model.dart';
import '../../../widgets/achievement_card.dart';
import '../../portfolio/screens/add_edit_achievement_screen.dart';
import '../../portfolio/screens/achievement_details_screen.dart';

class AdminUserDetailsScreen extends ConsumerWidget {
  final String userId;

  const AdminUserDetailsScreen({
    super.key,
    required this.userId,
  });

  Future<void> _handleDeleteUser(BuildContext context, WidgetRef ref, UserModel user) async {
    final locale = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale.deleteUser),
        content: Text(locale.deleteUserConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(locale.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(locale.yes),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Delete all user achievements first
        final achievementsAsync = ref.read(userAchievementsProvider(userId).future);
        final achievements = await achievementsAsync;
        
        final storageService = StorageService();
        for (final achievement in achievements) {
          await storageService.deleteFiles(achievement.imageUrls);
          await storageService.deleteFiles(achievement.videoUrls);
        }
        
        // Delete user
        final firestoreService = ref.read(firestoreServiceProvider);
        await firestoreService.deleteUser(userId);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(locale.userDeleted)),
          );
          Navigator.of(context).pop();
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
    final userAsync = ref.watch(userByIdProvider(userId));
    final achievementsAsync = ref.watch(userAchievementsProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.userDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Navigate to edit user screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Edit user - Coming soon')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: () {
              userAsync.whenData((user) {
                if (user != null) {
                  _handleDeleteUser(context, ref, user);
                }
              });
            },
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(locale.error),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userByIdProvider(userId));
              ref.invalidate(userAchievementsProvider(userId));
            },
            child: CustomScrollView(
              slivers: [
                // User Info Section
                SliverToBoxAdapter(
                  child: Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: user.isAdmin ? AppColors.primary : AppColors.secondary,
                                child: Icon(
                                  user.isAdmin ? Icons.admin_panel_settings : Icons.person,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.fullName,
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Chip(
                                      label: Text(user.isAdmin ? locale.admin : locale.user),
                                      backgroundColor: user.isAdmin 
                                          ? AppColors.primary.withOpacity(0.1)
                                          : AppColors.secondary.withOpacity(0.1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 32),
                          _buildInfoRow(context, locale.identityNumber, user.identityNumber),
                          if (user.email != null) _buildInfoRow(context, locale.email, user.email!),
                          _buildInfoRow(
                            context,
                            locale.birthday,
                            '${user.birthday.day}/${user.birthday.month}/${user.birthday.year}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Achievements Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          locale.userAchievements,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditAchievementScreen(
                                  userId: userId,
                                ),
                              ),
                            );
                            if (result == true) {
                              ref.invalidate(userAchievementsProvider(userId));
                            }
                          },
                          tooltip: locale.createAchievementForUser,
                        ),
                      ],
                    ),
                  ),
                ),

                // Achievements List
                achievementsAsync.when(
                  data: (achievements) {
                    if (achievements.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 80, color: AppColors.textSecondary),
                              const SizedBox(height: 16),
                              Text(
                                locale.noAchievements,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final achievement = achievements[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: AchievementCard(
                              achievement: achievement,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AchievementDetailsScreen(
                                      achievementId: achievement.id,
                                    ),
                                  ),
                                );
                                if (result == true) {
                                  ref.invalidate(userAchievementsProvider(userId));
                                }
                              },
                            ),
                          );
                        },
                        childCount: achievements.length,
                      ),
                    );
                  },
                  loading: () => const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => SliverFillRemaining(
                    child: Center(child: Text('${locale.error}: $error')),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('${locale.error}: $error')),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}


