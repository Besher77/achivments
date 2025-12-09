import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/achievements_provider.dart';
import '../../../widgets/achievement_card.dart';
import '../../../widgets/summary_card.dart';
import '../screens/add_edit_achievement_screen.dart';
import '../screens/achievement_details_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = AppLocalizations.of(context);
    final currentUserAsync = ref.watch(currentUserProvider);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(locale.home),
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => Navigator.pushNamed(context, '/profile'),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
          ],
        ),
        body: currentUserAsync.when(
          data: (user) {
            if (user == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(userAchievementsProvider(user.id));
                ref.invalidate(achievementsCountByStageProvider(user.id));
              },
              child: CustomScrollView(
                slivers: [
                  // Welcome Header
                  SliverToBoxAdapter(
                    child: Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final padding = screenWidth < 360 ? 16.0 : 24.0;
                        return Container(
                          padding: EdgeInsets.all(padding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${locale.welcome}, ${user.fullName}',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                locale.myAchievements,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Summary Cards
                  SliverToBoxAdapter(
                    child: _buildSummarySection(context, ref, user.id, locale),
                  ),

                  // Achievements List Header
                  SliverToBoxAdapter(
                    child: Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final padding = screenWidth < 360 ? 16.0 : 24.0;
                        return Padding(
                          padding: EdgeInsets.fromLTRB(padding, padding, padding, 16),
                          child: Text(
                            locale.myAchievements,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Achievements List
                  _buildAchievementsList(context, ref, user.id, locale),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('${locale.error}: $error'),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddEditAchievementScreen(),
              ),
            );
            if (result == true) {
              // Refresh achievements
              currentUserAsync.whenData((user) {
                if (user != null) {
                  ref.invalidate(userAchievementsProvider(user.id));
                  ref.invalidate(achievementsCountByStageProvider(user.id));
                }
              });
            }
          },
          icon: const Icon(Icons.add),
          label: Text(locale.addAchievement),
        ),
      ),
    );
  }

  Widget _buildSummarySection(
    BuildContext context,
    WidgetRef ref,
    String userId,
    AppLocalizations locale,
  ) {
    final achievementsCountAsync = ref.watch(achievementsCountByStageProvider(userId));
    final achievementsAsync = ref.watch(userAchievementsProvider(userId));

    return achievementsCountAsync.when(
      data: (counts) {
        final total = achievementsAsync.when(
          data: (achievements) => achievements.length,
          loading: () => 0,
          error: (_, __) => 0,
        );

        // Make height responsive
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;
        final cardHeight = screenHeight < 600 ? 110.0 : (screenWidth < 360 ? 115.0 : 130.0);
        
        return Container(
          height: cardHeight,
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth < 360 ? 16 : 24,
          ),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              SummaryCard(
                title: locale.totalAchievements,
                value: total.toString(),
                icon: Icons.star,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              SummaryCard(
                title: locale.primary,
                value: counts[AppConstants.stagePrimary]?.toString() ?? '0',
                icon: Icons.child_care,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 16),
              SummaryCard(
                title: locale.intermediate,
                value: counts[AppConstants.stageIntermediate]?.toString() ?? '0',
                icon: Icons.school,
                color: AppColors.accent,
              ),
              const SizedBox(width: 16),
              SummaryCard(
                title: locale.highSchool,
                value: counts[AppConstants.stageHighSchool]?.toString() ?? '0',
                icon: Icons.menu_book,
                color: AppColors.warning,
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, ___) => const SizedBox.shrink(),
    );
  }

  Widget _buildAchievementsList(
    BuildContext context,
    WidgetRef ref,
    String userId,
    AppLocalizations locale,
  ) {
    final achievementsAsync = ref.watch(userAchievementsProvider(userId));

    return achievementsAsync.when(
      data: (achievements) {
        if (achievements.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox,
                    size: 80,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    locale.noAchievements,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    locale.noAchievementsMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                      ref.invalidate(achievementsCountByStageProvider(userId));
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
        child: Center(
          child: Text('${locale.error}: $error'),
        ),
      ),
    );
  }
}
