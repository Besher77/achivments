import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/achievement_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/achievements_provider.dart';
import '../../../providers/app_settings_provider.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/custom_text_field.dart';

class AddEditAchievementScreen extends ConsumerStatefulWidget {
  final AchievementModel? achievement;
  final String? userId; // Optional: if provided, create achievement for this user (Admin only)

  const AddEditAchievementScreen({
    super.key,
    this.achievement,
    this.userId,
  });

  @override
  ConsumerState<AddEditAchievementScreen> createState() => _AddEditAchievementScreenState();
}

class _AddEditAchievementScreenState extends ConsumerState<AddEditAchievementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedType = AppConstants.achievementTypeCertificate;
  String _selectedStage = AppConstants.stagePrimary;
  DateTime? _selectedDate;
  final List<File> _selectedImages = [];
  final List<File> _selectedVideos = [];
  List<String> _existingImageUrls = [];
  List<String> _existingVideoUrls = [];
  bool _isLoading = false;
  
  // Track upload progress for each file
  final Map<File, double> _imageUploadProgress = {};
  final Map<File, double> _videoUploadProgress = {};
  String? _currentUploadStatus;

  @override
  void initState() {
    super.initState();
    if (widget.achievement != null) {
      _titleController.text = widget.achievement!.title;
      _descriptionController.text = widget.achievement!.description;
      _selectedType = widget.achievement!.type;
      _selectedStage = widget.achievement!.stage;
      _selectedDate = widget.achievement!.date;
      _existingImageUrls = List.from(widget.achievement!.imageUrls);
      _existingVideoUrls = List.from(widget.achievement!.videoUrls);
    } else {
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImages.add(File(pickedFile.path));
      });
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedVideos.add(File(pickedFile.path));
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final locale = ref.read(languageProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: locale == AppConstants.languageArabic ? const Locale('ar') : const Locale('en'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).date + ' ' + AppLocalizations.of(context).required)),
      );
      return;
    }

    final locale = AppLocalizations.of(context);
    final totalFiles = _selectedImages.length + _selectedVideos.length;
    bool dialogShown = false;
    
    // Show progress dialog if there are files to upload
    if (totalFiles > 0) {
      _showProgressDialog(context);
      dialogShown = true;
    }

    setState(() {
      _isLoading = true;
      _imageUploadProgress.clear();
      _videoUploadProgress.clear();
      _currentUploadStatus = totalFiles > 0 ? locale.uploadingFiles : locale.savingAchievement;
    });

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final storageService = StorageService();
      
      // Determine userId: use widget.userId if provided (admin), otherwise use current user
      // If editing, use achievement's userId; if creating new, use widget.userId or current user
      String targetUserId;
      if (widget.achievement != null) {
        // When editing, always use the achievement's original userId
        targetUserId = widget.achievement!.userId;
      } else if (widget.userId != null) {
        // Creating new achievement for specific user (admin)
        targetUserId = widget.userId!;
      } else {
        // Creating new achievement for current user
        final authService = await ref.read(authServiceInitializedProvider.future);
        final currentUser = await authService.getCurrentUser();
        if (currentUser == null) {
          throw Exception('User not logged in');
        }
        targetUserId = currentUser.id;
      }

      final achievementId = widget.achievement?.id ?? const Uuid().v4();
      
      // Upload new images with progress tracking
      List<String> newImageUrls = List.from(_existingImageUrls);
      if (_selectedImages.isNotEmpty) {
        for (int i = 0; i < _selectedImages.length; i++) {
        final imageFile = _selectedImages[i];
        setState(() {
          _currentUploadStatus = '${locale.uploading} ${i + 1}/${_selectedImages.length} ${locale.selectImage}';
        });
        
        TaskSnapshot? lastSnapshot;
        await for (final snapshot in storageService.uploadImageWithProgress(
          imageFile,
          targetUserId,
          achievementId,
        ))
        {
          if (mounted) {
            setState(() {
              final progress = snapshot.bytesTransferred / snapshot.totalBytes;
              _imageUploadProgress[imageFile] = progress;
            });
          }
          lastSnapshot = snapshot;
        }
        
        if (lastSnapshot != null) {
          final downloadUrl = await lastSnapshot.ref.getDownloadURL();
          newImageUrls.add(downloadUrl);
        }
        }
      }

      // Upload new videos with progress tracking
      List<String> newVideoUrls = List.from(_existingVideoUrls);
      if (_selectedVideos.isNotEmpty) {
        for (int i = 0; i < _selectedVideos.length; i++) {
        final videoFile = _selectedVideos[i];
        setState(() {
          _currentUploadStatus = '${locale.uploading} ${i + 1}/${_selectedVideos.length} ${locale.selectVideo}';
        });
        
        TaskSnapshot? lastSnapshot;
        await for (final snapshot in storageService.uploadVideoWithProgress(
          videoFile,
          targetUserId,
          achievementId,
        )) {
          if (mounted) {
            setState(() {
              final progress = snapshot.bytesTransferred / snapshot.totalBytes;
              _videoUploadProgress[videoFile] = progress;
            });
          }
          lastSnapshot = snapshot;
        }
        
        if (lastSnapshot != null) {
          final downloadUrl = await lastSnapshot.ref.getDownloadURL();
          newVideoUrls.add(downloadUrl);
        }
        }
      }

      // Save achievement
      setState(() {
        _currentUploadStatus = locale.savingAchievement;
      });

      final now = DateTime.now();
      final achievement = AchievementModel(
        id: achievementId,
        userId: targetUserId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        stage: _selectedStage,
        date: _selectedDate!,
        imageUrls: newImageUrls,
        videoUrls: newVideoUrls,
        tags: [],
        createdAt: widget.achievement?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.achievement != null) {
        await firestoreService.updateAchievement(achievement);
      } else {
        await firestoreService.createAchievement(achievement);
      }

      if (mounted) {
        // Close progress dialog only if it was shown
        if (dialogShown) {
          Navigator.of(context).pop(); // Close progress dialog
        }
        Navigator.of(context).pop(true); // Return to previous screen
      }
    } catch (e) {
      if (mounted) {
        // Close progress dialog only if it was shown
        if (dialogShown) {
          Navigator.of(context).pop(); // Close progress dialog on error
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context).error}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _imageUploadProgress.clear();
          _videoUploadProgress.clear();
          _currentUploadStatus = null;
        });
      }
    }
  }

  void _showProgressDialog(BuildContext context) {
    final locale = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StreamBuilder<void>(
        stream: Stream.periodic(const Duration(milliseconds: 100)),
        builder: (context, snapshot) {
          final totalFiles = _selectedImages.length + _selectedVideos.length;
          double totalProgress = 0.0;

          // Calculate total progress
          if (totalFiles > 0) {
            double imageProgress = 0.0;
            for (final progress in _imageUploadProgress.values) {
              imageProgress += progress;
            }
            imageProgress = _selectedImages.isNotEmpty ? imageProgress / _selectedImages.length : 0.0;

            double videoProgress = 0.0;
            for (final progress in _videoUploadProgress.values) {
              videoProgress += progress;
            }
            videoProgress = _selectedVideos.isNotEmpty ? videoProgress / _selectedVideos.length : 0.0;

            if (_selectedImages.isNotEmpty && _selectedVideos.isNotEmpty) {
              totalProgress = (imageProgress + videoProgress) / 2.0;
            } else if (_selectedImages.isNotEmpty) {
              totalProgress = imageProgress;
            } else {
              totalProgress = videoProgress;
            }
          }

          return PopScope(
            canPop: false,
            child: AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    _currentUploadStatus ?? locale.uploading,
                    style: Theme.of(dialogContext).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (totalFiles > 0) ...[
                    LinearProgressIndicator(value: totalProgress),
                    const SizedBox(height: 8),
                    Text(
                      '${(totalProgress * 100).toStringAsFixed(0)}%',
                      style: Theme.of(dialogContext).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final isRTL = ref.watch(languageProvider) == AppConstants.languageArabic;
    final isEditing = widget.achievement != null;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(isEditing ? locale.editAchievement : locale.addAchievement,style: TextStyle(
            color: Colors.white
          ),),
          actions: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: _handleSave,
              ),
          ],
        ),
        body: Builder(
          builder: (context) {
            final screenWidth = MediaQuery.of(context).size.width;
            final padding = screenWidth < 360 ? 16.0 : 24.0;
            final thumbSize = screenWidth < 360 ? 80.0 : 100.0;
            
            return SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    CustomTextField(
                      label: locale.title,
                      controller: _titleController,
                      validator: (value) => ValidationUtils.validateRequired(value, locale.title),
                      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 16),
                    
                    // Description
                    CustomTextField(
                      label: locale.description,
                      controller: _descriptionController,
                      validator: (value) => ValidationUtils.validateRequired(value, locale.description),
                      maxLines: 4,
                      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 16),
                    
                    // Type Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: InputDecoration(labelText: locale.type),
                      items: [
                        DropdownMenuItem(value: AppConstants.achievementTypeCertificate, child: Text(locale.certificate)),
                        DropdownMenuItem(value: AppConstants.achievementTypeAward, child: Text(locale.award)),
                        DropdownMenuItem(value: AppConstants.achievementTypeProject, child: Text(locale.project)),
                        DropdownMenuItem(value: AppConstants.achievementTypeActivity, child: Text(locale.activity)),
                        DropdownMenuItem(value: AppConstants.achievementTypeOther, child: Text(locale.other)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Stage Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStage,
                      decoration: InputDecoration(labelText: locale.stage),
                      items: [
                        DropdownMenuItem(value: AppConstants.stagePrimary, child: Text(locale.primary)),
                        DropdownMenuItem(value: AppConstants.stageIntermediate, child: Text(locale.intermediate)),
                        DropdownMenuItem(value: AppConstants.stageHighSchool, child: Text(locale.highSchool)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedStage = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: locale.date),
                        child: Text(
                          _selectedDate != null
                              ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                              : locale.selectDate,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Attachments Section
                    Text(
                      locale.attachments,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Images
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Existing images
                        ..._existingImageUrls.map((url) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                url,
                                width: thumbSize,
                                height: thumbSize,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _existingImageUrls.remove(url);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        )),
                        // Selected images with progress
                        ..._selectedImages.map((file) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                file,
                                width: thumbSize,
                                height: thumbSize,
                                fit: BoxFit.cover,
                              ),
                            ),
                            // Upload progress overlay
                            if (_imageUploadProgress.containsKey(file))
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: _imageUploadProgress[file],
                                      strokeWidth: 3,
                                      backgroundColor: Colors.white30,
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: _isLoading ? null : () {
                                  setState(() {
                                    _selectedImages.remove(file);
                                    _imageUploadProgress.remove(file);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: _isLoading ? Colors.grey : Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        )),
                        // Add image button
                        InkWell(
                          onTap: _pickImage,
                          child: Container(
                            width: thumbSize,
                            height: thumbSize,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate, color: AppColors.textSecondary),
                                const SizedBox(height: 4),
                                Text(
                                  locale.selectImage,
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Videos
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Existing videos
                        ..._existingVideoUrls.map((url) => Container(
                          width: thumbSize,
                          height: thumbSize,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(Icons.video_library, size: 40),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _existingVideoUrls.remove(url);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                        // Selected videos with progress
                        ..._selectedVideos.map((file) => Container(
                          width: thumbSize,
                          height: thumbSize,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(Icons.video_library, size: 40),
                              ),
                              // Upload progress overlay
                              if (_videoUploadProgress.containsKey(file))
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value: _videoUploadProgress[file],
                                        strokeWidth: 3,
                                        backgroundColor: Colors.white30,
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: _isLoading ? null : () {
                                    setState(() {
                                      _selectedVideos.remove(file);
                                      _videoUploadProgress.remove(file);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: _isLoading ? Colors.grey : Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                        // Add video button
                        InkWell(
                          onTap: _pickVideo,
                          child: Container(
                            width: thumbSize,
                            height: thumbSize,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.video_call, color: AppColors.textSecondary),
                                const SizedBox(height: 4),
                                Text(
                                  locale.selectVideo,
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
