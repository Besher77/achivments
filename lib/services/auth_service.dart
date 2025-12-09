import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

/// Custom authentication service using Firestore
/// Note: For MVP, passwords are stored as plain text.
/// In production, implement proper hashing (e.g., bcrypt) before saving.
class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SharedPreferences _prefs;

  AuthService(this._prefs);

  /// Sign up a new user (default role: user)
  /// Returns the user ID if successful, null if identity number already exists
  Future<String?> signUp({
    required String fullName,
    String? email,
    required String identityNumber,
    required String password,
    required DateTime birthday,
  }) async {
    return signUpWithRole(
      fullName: fullName,
      email: email,
      identityNumber: identityNumber,
      password: password,
      birthday: birthday,
      role: AppConstants.roleUser,
    );
  }

  /// Sign up a new admin user
  /// Returns the user ID if successful, null if identity number already exists
  Future<String?> signUpAdmin({
    required String fullName,
    String? email,
    required String identityNumber,
    required String password,
    required DateTime birthday,
  }) async {
    return signUpWithRole(
      fullName: fullName,
      email: email,
      identityNumber: identityNumber,
      password: password,
      birthday: birthday,
      role: AppConstants.roleAdmin,
    );
  }

  /// Sign up with specific role
  /// Returns the user ID if successful, null if identity number already exists
  Future<String?> signUpWithRole({
    required String fullName,
    String? email,
    required String identityNumber,
    required String password,
    required DateTime birthday,
    required String role,
  }) async {
    try {
      // Check if identity number already exists
      final existingUserQuery = await _firestore
          .collection(AppConstants.usersCollection)
          .where('identityNumber', isEqualTo: identityNumber)
          .limit(1)
          .get();

      if (existingUserQuery.docs.isNotEmpty) {
        return null; // Identity number already exists
      }

      // Create new user document
      final userRef = _firestore.collection(AppConstants.usersCollection).doc();
      final now = DateTime.now();

      final user = UserModel(
        id: userRef.id,
        email: email,
        identityNumber: identityNumber,
        password: password, // In production, hash this first
        fullName: fullName,
        birthday: birthday,
        role: role,
        createdAt: now,
        updatedAt: now,
      );

      await userRef.set(user.toMap());

      // Save user session
      await _saveSession(user.id, identityNumber);

      return user.id;
    } catch (e) {
      print('Sign up error: $e');
      rethrow;
    }
  }

  /// Login with identity number and password
  /// Returns UserModel if successful, null if credentials are invalid
  Future<UserModel?> login({
    required String identityNumber,
    required String password,
  }) async {
    try {
      final userQuery = await _firestore
          .collection(AppConstants.usersCollection)
          .where('identityNumber', isEqualTo: identityNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return null; // User not found
      }

      final userData = userQuery.docs.first.data();
      final storedPassword = userData['password'];

      // For MVP: simple string comparison
      // In production: use password hashing comparison
      if (storedPassword != password) {
        return null; // Invalid password
      }

      final user = UserModel.fromMap(userData);

      // Save user session
      await _saveSession(user.id, identityNumber);

      return user;
    } catch (e) {
      print('Login error: $e');
      rethrow;
    }
  }

  /// Get current logged in user
  Future<UserModel?> getCurrentUser() async {
    try {
      final userId = _prefs.getString(AppConstants.keyUserId);
      if (userId == null) {
        return null;
      }

      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        // User was deleted, clear session
        await logout();
        return null;
      }

      return UserModel.fromMap(userDoc.data()!);
    } catch (e) {
      print('Get current user error: $e');
      return null;
    }
  }

  /// Force logout a specific user by clearing their session
  /// Note: This only works if called from the same device where the user is logged in
  /// For remote logout, we rely on getCurrentUser checking if user exists
  Future<void> forceLogoutUser(String userId) async {
    final currentUserId = _prefs.getString(AppConstants.keyUserId);
    // Only logout if this is the user's current session
    if (currentUserId == userId) {
      await logout();
    }
  }

  /// Check if user is logged in
  bool isLoggedIn() {
    return _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  /// Logout user
  Future<void> logout() async {
    await _prefs.remove(AppConstants.keyUserId);
    await _prefs.remove(AppConstants.keyUserIdentityNumber);
    await _prefs.setBool(AppConstants.keyIsLoggedIn, false);
  }

  /// Save user session to SharedPreferences
  Future<void> _saveSession(String userId, String identityNumber) async {
    await _prefs.setString(AppConstants.keyUserId, userId);
    await _prefs.setString(AppConstants.keyUserIdentityNumber, identityNumber);
    await _prefs.setBool(AppConstants.keyIsLoggedIn, true);
  }

  /// Update user profile
  Future<void> updateProfile({
    required String userId,
    String? email,
    String? fullName,
    DateTime? birthday,
  }) async {
    try {
      final userRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId);

      final updateData = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (email != null) updateData['email'] = email;
      if (fullName != null) updateData['fullName'] = fullName;
      if (birthday != null) updateData['birthday'] = birthday.toIso8601String();

      await userRef.update(updateData);
    } catch (e) {
      print('Update profile error: $e');
      rethrow;
    }
  }
}
