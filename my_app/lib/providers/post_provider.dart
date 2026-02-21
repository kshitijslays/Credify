import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/firestore_service.dart';

class PostProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Subscribe to realtime posts stream
  void subscribeToPosts() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getPostsStream().listen(
      (posts) {
        _posts = posts;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Create a new post
  Future<String?> createPost(PostModel post) async {
    try {
      final id = await _firestoreService.createPost(post);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Delete a post
  Future<void> deletePost(String postId) async {
    try {
      await _firestoreService.deletePost(postId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Vote on a post
  Future<void> voteOnPost(String postId, bool isUpvote) async {
    try {
      final field = isUpvote ? 'upvotes' : 'downvotes';
      await _firestoreService.updatePost(postId, {
        field: (isUpvote
            ? (_posts.firstWhere((p) => p.id == postId).upvotes + 1)
            : (_posts.firstWhere((p) => p.id == postId).downvotes + 1)),
      });
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
