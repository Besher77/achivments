import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../core/constants/app_constants.dart';

/// Firebase Storage service for uploading images and videos
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload an image file
  /// Returns the download URL
  Future<String> uploadImage(File imageFile, String userId, String achievementId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.storageAchievementsPath)
          .child(userId)
          .child(achievementId)
          .child('images')
          .child(fileName);

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Upload image error: $e');
      rethrow;
    }
  }

  /// Upload an image file with progress tracking
  /// Returns a stream of upload progress and the download URL
  Stream<TaskSnapshot> uploadImageWithProgress(
    File imageFile,
    String userId,
    String achievementId,
  ) async* {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.storageAchievementsPath)
          .child(userId)
          .child(achievementId)
          .child('images')
          .child(fileName);

      final uploadTask = ref.putFile(imageFile);
      
      yield* uploadTask.snapshotEvents;
    } catch (e) {
      print('Upload image error: $e');
      rethrow;
    }
  }

  /// Upload a video file
  /// Returns the download URL
  Future<String> uploadVideo(File videoFile, String userId, String achievementId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
      final ref = _storage
          .ref()
          .child(AppConstants.storageAchievementsPath)
          .child(userId)
          .child(achievementId)
          .child('videos')
          .child(fileName);

      final uploadTask = ref.putFile(videoFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Upload video error: $e');
      rethrow;
    }
  }

  /// Upload a video file with progress tracking
  /// Returns a stream of upload progress and the download URL
  Stream<TaskSnapshot> uploadVideoWithProgress(
    File videoFile,
    String userId,
    String achievementId,
  ) async* {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
      final ref = _storage
          .ref()
          .child(AppConstants.storageAchievementsPath)
          .child(userId)
          .child(achievementId)
          .child('videos')
          .child(fileName);

      final uploadTask = ref.putFile(videoFile);
      
      yield* uploadTask.snapshotEvents;
    } catch (e) {
      print('Upload video error: $e');
      rethrow;
    }
  }

  /// Delete a file from storage by URL
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      print('Delete file error: $e');
      // Don't rethrow - file might not exist or already deleted
    }
  }

  /// Delete multiple files
  Future<void> deleteFiles(List<String> fileUrls) async {
    await Future.wait(fileUrls.map((url) => deleteFile(url)));
  }
}
