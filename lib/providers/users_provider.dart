import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'achievements_provider.dart'; // Import firestoreServiceProvider

/// All users stream provider (Admin only)
final allUsersProvider = StreamProvider<List<UserModel>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getAllUsers();
});

/// User by ID provider
final userByIdProvider = FutureProvider.family<UserModel?, String>((ref, userId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getUserById(userId);
});
