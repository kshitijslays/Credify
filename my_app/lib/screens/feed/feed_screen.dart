import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/feed/post_card.dart';
import '../../services/firestore_service.dart';
import '../../models/post_model.dart';
import 'package:intl/intl.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Credify",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: firestoreService.getPostsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading feed: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.feed_outlined,
                      size: 64, color: AppColors.textGray.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    "No posts yet",
                    style: TextStyle(color: AppColors.textGray, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];

              // Format time (e.g., "2h ago")
              String timeAgo = _formatTime(post.createdAt);

              return PostCard(
                username: post.authorName,
                authorPhotoUrl: post.authorPhotoUrl,
                content: post.content,
                mediaUrls: post.mediaUrls,
                mediaTypes: post.mediaTypes,
                aiScore: (post.credibilityScore * 100).toInt(),
                realPercent: post.realVotes, 
                fakePercent: post.fakeVotes,
                notSurePercent: post.notSureVotes,
                time: timeAgo,
                category: post.category,
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final Duration diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 7) {
      return DateFormat('MMM d').format(dateTime);
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }
}