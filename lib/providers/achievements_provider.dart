import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/achievement_model.dart';
import '../services/firestore_service.dart';

/// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// User achievements stream provider
final userAchievementsProvider = StreamProvider.family<List<AchievementModel>, String>(
  (ref, userId) {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return firestoreService.getUserAchievements(userId);
  },
);

/// Achievements count by stage provider
final achievementsCountByStageProvider = FutureProvider.family<Map<String, int>, String>(
  (ref, userId) async {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return firestoreService.getAchievementsCountByStage(userId);
  },
);

/// Single achievement by ID provider
final achievementByIdProvider = FutureProvider.family<AchievementModel?, String>(
  (ref, achievementId) async {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return firestoreService.getAchievementById(achievementId);
  },
);
