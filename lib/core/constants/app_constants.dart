/// Application constants
class AppConstants {
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String achievementsCollection = 'achievements';
  static const String storageAchievementsPath = 'achievements';
  
  // SharedPreferences Keys
  static const String keyUserId = 'user_id';
  static const String keyUserIdentityNumber = 'user_identity_number';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyLanguage = 'language';
  static const String keyTheme = 'theme';
  
  // Languages
  static const String languageEnglish = 'en';
  static const String languageArabic = 'ar';
  
  // Achievement Types
  static const String achievementTypeCertificate = 'certificate';
  static const String achievementTypeAward = 'award';
  static const String achievementTypeProject = 'project';
  static const String achievementTypeActivity = 'activity';
  static const String achievementTypeOther = 'other';
  
  // Achievement Stages
  static const String stagePrimary = 'primary';
  static const String stageIntermediate = 'intermediate';
  static const String stageHighSchool = 'high_school';
  
  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';
  
  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration animationDurationFast = Duration(milliseconds: 150);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);
}
