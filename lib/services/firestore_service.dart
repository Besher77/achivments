import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/achievement_model.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

/// Firestore service for achievements and users
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Get all users (Admin only)
  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    });
  }
  
  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      print('Get user error: $e');
      return null;
    }
  }
  
  /// Delete user (Admin only)
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();
    } catch (e) {
      print('Delete user error: $e');
      rethrow;
    }
  }
  
  /// Update user (Admin only)
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .update({
        ...user.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Update user error: $e');
      rethrow;
    }
  }

  /// Create a new achievement
  Future<String> createAchievement(AchievementModel achievement) async {
    try {
      final achievementRef = _firestore
          .collection(AppConstants.achievementsCollection)
          .doc(achievement.id);

      await achievementRef.set(achievement.toMap());
      return achievement.id;
    } catch (e) {
      print('Create achievement error: $e');
      rethrow;
    }
  }

  /// Get all achievements for a user
  Stream<List<AchievementModel>> getUserAchievements(String userId) {
    return _firestore
        .collection(AppConstants.achievementsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AchievementModel.fromMap(doc.data()))
          .toList();
    });
  }

  /// Get a single achievement by ID
  Future<AchievementModel?> getAchievementById(String achievementId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.achievementsCollection)
          .doc(achievementId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return AchievementModel.fromMap(doc.data()!);
    } catch (e) {
      print('Get achievement error: $e');
      return null;
    }
  }

  /// Update an achievement
  Future<void> updateAchievement(AchievementModel achievement) async {
    try {
      await _firestore
          .collection(AppConstants.achievementsCollection)
          .doc(achievement.id)
          .update({
        ...achievement.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Update achievement error: $e');
      rethrow;
    }
  }

  /// Delete an achievement
  Future<void> deleteAchievement(String achievementId) async {
    try {
      await _firestore
          .collection(AppConstants.achievementsCollection)
          .doc(achievementId)
          .delete();
    } catch (e) {
      print('Delete achievement error: $e');
      rethrow;
    }
  }

  /// Get achievements count by stage
  Future<Map<String, int>> getAchievementsCountByStage(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.achievementsCollection)
          .where('userId', isEqualTo: userId)
          .get();

      final counts = <String, int>{
        AppConstants.stagePrimary: 0,
        AppConstants.stageIntermediate: 0,
        AppConstants.stageHighSchool: 0,
      };

      for (final doc in snapshot.docs) {
        final stage = doc.data()['stage'] as String;
        if (counts.containsKey(stage)) {
          counts[stage] = (counts[stage] ?? 0) + 1;
        }
      }

      return counts;
    } catch (e) {
      print('Get achievements count error: $e');
      return {
        AppConstants.stagePrimary: 0,
        AppConstants.stageIntermediate: 0,
        AppConstants.stageHighSchool: 0,
      };
    }
  }
}
