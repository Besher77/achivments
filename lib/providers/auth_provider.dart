import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized');
});

/// Initialize auth service with SharedPreferences
final authServiceInitializedProvider = FutureProvider<AuthService>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return AuthService(prefs);
});

/// Current user provider
/// Periodically checks if user still exists (to handle deletion by admin)
final currentUserProvider = StreamProvider<UserModel?>((ref) async* {
  final authService = await ref.watch(authServiceInitializedProvider.future);
  
  // Initial check
  if (!authService.isLoggedIn()) {
    yield null;
    return;
  }
  
  // Get current user - this will auto-logout if user was deleted
  final user = await authService.getCurrentUser();
  if (user == null) {
    yield null;
    return;
  }
  
  yield user;
  
  // Periodically check if user still exists (every 10 seconds)
  // This ensures users get logged out automatically if deleted by admin
  await for (final _ in Stream.periodic(const Duration(seconds: 10))) {
    if (!authService.isLoggedIn()) {
      yield null;
      return;
    }
    
    final currentUser = await authService.getCurrentUser();
    if (currentUser == null) {
      // User was deleted, session was cleared
      yield null;
      return;
    }
    
    yield currentUser;
  }
});
