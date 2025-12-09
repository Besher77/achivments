import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;
import '../../../l10n/app_localizations.dart';
import '../../../providers/achievements_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/storage_service.dart';
import '../../../services/firestore_service.dart';
import '../../../models/media_item.dart';
import 'add_edit_achievement_screen.dart';
import 'media_gallery_screen.dart';

class AchievementDetailsScreen extends ConsumerWidget {
  final String achievementId;

  const AchievementDetailsScreen({
    super.key,
    required this.achievementId,
  });

  String _getTypeLabel(String type, AppLocalizations locale) {
    switch (type) {
      case AppConstants.achievementTypeCertificate:
        return locale.certificate;
      case AppConstants.achievementTypeAward:
        return locale.award;
      case AppConstants.achievementTypeProject:
        return locale.project;
      case AppConstants.achievementTypeActivity:
        return locale.activity;
      default:
        return locale.other;
    }
  }

  String _getStageLabel(String stage, AppLocalizations locale) {
    switch (stage) {
      case AppConstants.stagePrimary:
        return locale.primary;
      case AppConstants.stageIntermediate:
        return locale.intermediate;
      case AppConstants.stageHighSchool:
        return locale.highSchool;
      default:
        return stage;
    }
  }

  Widget _buildMediaGallery(BuildContext context, achievement, double thumbSize) {
    // Combine all media items (images + videos)
    final mediaItems = <MediaItem>[];
    
    // Add images
    for (int i = 0; i < achievement.imageUrls.length; i++) {
      mediaItems.add(MediaItem(
        url: achievement.imageUrls[i],
        type: MediaType.image,
        index: mediaItems.length,
      ));
    }
    
    // Add videos
    for (int i = 0; i < achievement.videoUrls.length; i++) {
      mediaItems.add(MediaItem(
        url: achievement.videoUrls[i],
        type: MediaType.video,
        index: mediaItems.length,
      ));
    }

    if (mediaItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: thumbSize,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mediaItems.length,
        itemBuilder: (context, index) {
          final item = mediaItems[index];
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MediaGalleryScreen(
                      mediaItems: mediaItems,
                      initialIndex: index,
                    ),
                  ),
                );
              },
              child: SizedBox(
                width: thumbSize,
                height: thumbSize,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item.type == MediaType.image)
                        Image.network(
                          item.url,
                          width: thumbSize,
                          height: thumbSize,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                color: AppColors.border,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.image_not_supported,
                                color: AppColors.textSecondary,
                                size: thumbSize * 0.3,
                              ),
                            );
                          },
                        )
                      else
                        Container(
                          width: thumbSize,
                          height: thumbSize,
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.video_library,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      // Video play icon overlay
                      if (item.type == MediaType.video)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_filled,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context, WidgetRef ref) async {
    final locale = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale.confirmDelete),
        content: Text(locale.deleteConfirmationMessage),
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
        final achievementAsync = ref.read(achievementByIdProvider(achievementId).future);
        final achievement = await achievementAsync;
        
        if (achievement != null) {
          // Delete media files from storage
          final storageService = StorageService();
          await storageService.deleteFiles(achievement.imageUrls);
          await storageService.deleteFiles(achievement.videoUrls);
          
          // Delete achievement document
          final firestoreService = ref.read(firestoreServiceProvider);
          await firestoreService.deleteAchievement(achievementId);
          
          if (context.mounted) {
            ref.invalidate(achievementByIdProvider(achievementId));
            ref.invalidate(userAchievementsProvider(achievement.userId));
            Navigator.of(context).pop(true);
          }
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
    final achievementData = ref.watch(achievementByIdProvider(achievementId));

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.achievementDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final achievementAsync = ref.read(achievementByIdProvider(achievementId).future);
              final achievement = await achievementAsync;
              if (achievement != null && context.mounted) {
                // Check if current user is admin - if so, pass userId to allow editing any user's achievement
                final authService = await ref.read(authServiceInitializedProvider.future);
                final currentUser = await authService.getCurrentUser();
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditAchievementScreen(
                      achievement: achievement,
                      userId: currentUser?.isAdmin == true ? achievement.userId : null,
                    ),
                  ),
                );
                if (result == true && context.mounted) {
                  ref.invalidate(userAchievementsProvider(achievement.userId));
                  ref.invalidate(achievementByIdProvider(achievementId));
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: () => _handleDelete(context, ref),
          ),
        ],
      ),
      body: achievementData.when(
        data: (achievement) {
          if (achievement == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    locale.error,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Achievement not found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          final screenWidth = MediaQuery.of(context).size.width;
          final padding = screenWidth < 360 ? 16.0 : 24.0;
          final imageSize = screenWidth < 360 ? 150.0 : 200.0;
          
          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  achievement.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Type and Stage chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(_getTypeLabel(achievement.type, locale)),
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    ),
                    Chip(
                      label: Text(_getStageLabel(achievement.stage, locale)),
                      backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                    ),
                    Chip(
                      label: Text(app_date_utils.DateUtils.formatDate(achievement.date)),
                      backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Description
                Text(
                  locale.description,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  achievement.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                
                // Media Gallery (Images & Videos)
                if (achievement.imageUrls.isNotEmpty || achievement.videoUrls.isNotEmpty) ...[
                  Text(
                    locale.attachments,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildMediaGallery(context, achievement, imageSize),
                  const SizedBox(height: 24),
                ],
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
}
