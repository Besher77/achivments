import 'package:flutter/material.dart' hide DateUtils;
import '../models/achievement_model.dart';
import '../core/theme/colors.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart' as app_date_utils;
import '../l10n/app_localizations.dart';

/// Achievement card widget for displaying achievements in lists
class AchievementCard extends StatelessWidget {
  final AchievementModel achievement;
  final VoidCallback onTap;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.onTap,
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

  Color _getTypeColor(String type) {
    switch (type) {
      case AppConstants.achievementTypeCertificate:
        return AppColors.primary;
      case AppConstants.achievementTypeAward:
        return AppColors.warning;
      case AppConstants.achievementTypeProject:
        return AppColors.secondary;
      case AppConstants.achievementTypeActivity:
        return AppColors.accent;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final thumbnailSize = screenWidth < 360 ? 70.0 : 80.0;
    final padding = screenWidth < 360 ? 12.0 : 16.0;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail or Icon
              if (achievement.imageUrls.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    achievement.imageUrls.first,
                    width: thumbnailSize,
                    height: thumbnailSize,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: thumbnailSize,
                        height: thumbnailSize,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.image_not_supported,
                          color: AppColors.textSecondary,
                          size: thumbnailSize * 0.5,
                        ),
                      );
                    },
                  ),
                )
              else
                Container(
                  width: thumbnailSize,
                  height: thumbnailSize,
                  decoration: BoxDecoration(
                    color: _getTypeColor(achievement.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(achievement.type),
                    color: _getTypeColor(achievement.type),
                    size: thumbnailSize * 0.5,
                  ),
                ),
              SizedBox(width: screenWidth < 360 ? 12 : 16),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      achievement.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getTypeColor(achievement.type).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getTypeLabel(achievement.type, locale),
                            style: TextStyle(
                              color: _getTypeColor(achievement.type),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getStageLabel(achievement.stage, locale),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app_date_utils.DateUtils.formatDate(achievement.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case AppConstants.achievementTypeCertificate:
        return Icons.verified;
      case AppConstants.achievementTypeAward:
        return Icons.emoji_events;
      case AppConstants.achievementTypeProject:
        return Icons.work;
      case AppConstants.achievementTypeActivity:
        return Icons.sports;
      default:
        return Icons.star;
    }
  }
}
