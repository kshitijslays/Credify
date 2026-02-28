import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../models/post_model.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentController = TextEditingController();
  final _sourceUrlController = TextEditingController();
  String _selectedCategory = 'General';
  bool _isLoading = false;

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  final ImagePicker _imagePicker = ImagePicker();

  // Selected media files
  final List<XFile> _selectedMedia = [];
  final List<String> _selectedMediaTypes = []; // 'image' or 'video'

  final List<String> _categories = [
    'General',
    'Politics',
    'Science',
    'Health',
    'Technology',
    'Finance',
    'Entertainment',
    'Sports',
  ];

  @override
  void dispose() {
    _contentController.dispose();
    _sourceUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1080,
    );
    if (images.isNotEmpty) {
      setState(() {
        _selectedMedia.addAll(images);
        _selectedMediaTypes.addAll(List.filled(images.length, 'image'));
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? video = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 5),
    );
    if (video != null) {
      setState(() {
        _selectedMedia.add(video);
        _selectedMediaTypes.add('video');
      });
    }
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedMedia.removeAt(index);
      _selectedMediaTypes.removeAt(index);
    });
  }

  Future<void> _submitPost() async {
    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedMedia.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something or add media')),
      );
      return;
    }

    final User? user = _authService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to post')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload media files
      List<String> mediaUrls = [];
      List<String> mediaTypes = [];

      print('Starting media upload for ${_selectedMedia.length} files...');

      for (int i = 0; i < _selectedMedia.length; i++) {
        final xFile = _selectedMedia[i];
        final type = _selectedMediaTypes[i];
        print('Processing media $i: ${xFile.name} ($type)...');
        
        try {
          // Check file size (Supabase Free Tier limit is 50MB)
          final int length = await xFile.length();
          print('File size: $length bytes');
          if (length > 50 * 1024 * 1024) {
            throw 'File too large (${(length / (1024 * 1024)).toStringAsFixed(1)}MB). Max limit is 50MB for free storage.';
          }

          print('Reading bytes for media $i...');
          final bytes = await xFile.readAsBytes().timeout(
            const Duration(seconds: 60),
            onTimeout: () => throw 'Timeout reading file #${i + 1}',
          );
          print('Read ${bytes.length} bytes for media $i');
          
          // Better extension detection
          String ext = _getFileExtension(xFile.name, xFile.path);
          if (ext.isEmpty) {
            ext = type == 'video' ? 'mp4' : 'jpg';
          }
          
          final path = 'posts/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$i.$ext';

          // Robust Content-Type mapping
          String contentType;
          if (type == 'video') {
            contentType = 'video/$ext';
            if (ext == 'mov') contentType = 'video/quicktime';
          } else {
            contentType = 'image/$ext';
            if (ext == 'jpg' || ext == 'jpeg') contentType = 'image/jpeg';
            if (ext == 'png') contentType = 'image/png';
          }
          
          print('Uploading to path: $path with Content-Type: $contentType');
          
          final uploadTask = _storageService.uploadBytes(
            path: path,
            bytes: bytes,
            contentType: contentType,
          );

          final url = await uploadTask.timeout(
            const Duration(seconds: 300), // 5 minutes for videos
            onTimeout: () {
              print('Upload TIMEOUT reached for media $i');
              throw 'Upload timeout (5 min) for media #${i + 1}. Check your internet or Supabase bucket settings.';
            },
          );
          
          print('Upload successful for media $i, URL: $url');
          
          mediaUrls.add(url);
          mediaTypes.add(type);
        } catch (uploadError) {
          print('!!! Failed to upload media $i: $uploadError');
          rethrow;
        }
      }

      final now = DateTime.now();
      final post = PostModel(
        id: '',
        authorId: user.uid,
        authorName: user.displayName ?? user.email ?? 'Anonymous',
        authorPhotoUrl: user.photoURL,
        content: content,
        mediaUrls: mediaUrls,
        mediaTypes: mediaTypes,
        sourceUrl: _sourceUrlController.text.trim().isNotEmpty
            ? _sourceUrlController.text.trim()
            : null,
        category: _selectedCategory,
        createdAt: now,
        updatedAt: now,
      );

      debugPrint('Creating post in Firestore...');
      await _firestoreService.createPost(post).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw 'Timeout creating post in database',
      );
      debugPrint('Post created!');

      try {
        await _firestoreService.incrementUserPosts(user.uid).timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('incrementUserPosts failed (non-critical): $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post created successfully!')),
        );
        _contentController.clear();
        _sourceUrlController.clear();
        setState(() {
          _selectedCategory = 'General';
          _selectedMedia.clear();
          _selectedMediaTypes.clear();
        });
      }
    } catch (e) {
      debugPrint('Error creating post: $e');
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.contains('FAILED_PRECONDITION')) {
          errorMsg = "Firestore index is building. Please try again in a few minutes.";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.falseRed,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Post"),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submitPost,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    "Post",
                    style: TextStyle(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content field
            TextField(
              controller: _contentController,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              maxLines: 6,
              decoration: InputDecoration(
                hintText:
                    "What's happening? Share news, claims, or information...",
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                border: InputBorder.none,
              ),
            ),
            const Divider(color: AppColors.borderGray),

            // Selected media preview
            if (_selectedMedia.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedMedia.length,
                  itemBuilder: (context, index) {
                    final isVideo = _selectedMediaTypes[index] == 'video';
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBlack,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: AppColors.borderGray, width: 0.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: isVideo
                                  ? const Center(
                                      child: Icon(Icons.videocam,
                                          color: AppColors.primaryRed,
                                          size: 40),
                                    )
                                  : FutureBuilder<Uint8List>(
                                      future:
                                          _selectedMedia[index].readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          return Image.memory(
                                            snapshot.data!,
                                            fit: BoxFit.cover,
                                            width: 120,
                                            height: 120,
                                          );
                                        }
                                        return const Center(
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        );
                                      },
                                    ),
                            ),
                          ),
                          // Remove button
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeMedia(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black87,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                          // Video badge
                          if (isVideo)
                            Positioned(
                              bottom: 4,
                              left: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text("VIDEO",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 10)),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(color: AppColors.borderGray),
            ],

            const SizedBox(height: 12),

            // Source URL
            TextField(
              controller: _sourceUrlController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Source URL (optional)",
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                prefixIcon: const Icon(Icons.link, color: AppColors.textGray),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category selector
            const Text(
              "Category",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = category),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryRed
                          : AppColors.surfaceBlack,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryRed
                            : AppColors.borderGray,
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textGray,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Add media buttons
            Row(
              children: [
                _actionButton(Icons.image_outlined, "Image", _pickImages),
                const SizedBox(width: 12),
                _actionButton(Icons.videocam_outlined, "Video", _pickVideo),
              ],
            ),

            // Upload progress hint
            if (_isLoading) ...[
              const SizedBox(height: 16),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Uploading media & creating post...",
                    style: TextStyle(color: AppColors.textGray, fontSize: 13),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.borderGray),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: _isLoading ? null : onPressed,
      icon: Icon(icon, color: AppColors.textGray, size: 18),
      label:
          Text(label, style: const TextStyle(color: AppColors.textGray, fontSize: 13)),
    );
  }

  String _getFileExtension(String name, String path) {
    try {
      if (name.contains('.')) {
        return name.split('.').last.toLowerCase();
      }
      if (path.contains('.')) {
        return path.split('.').last.toLowerCase();
      }
    } catch (_) {}
    return '';
  }
}
