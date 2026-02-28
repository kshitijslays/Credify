import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/colors.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/post_model.dart';
import '../../widgets/feed/post_card.dart';
import '../../widgets/profile/profile_header.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const ProfileHeader(),
                  const SizedBox(height: 16),
                  // Edit profile button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.borderGray),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Edit Profile",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.borderGray),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                          onPressed: () async {
                            await AuthService().signOut();
                          },
                          child: const Text(
                            "Logout",
                            style: TextStyle(color: AppColors.primaryRed),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                const TabBar(
                  indicatorColor: AppColors.primaryRed,
                  labelColor: AppColors.primaryRed,
                  unselectedLabelColor: AppColors.textGray,
                  tabs: [
                    Tab(icon: Icon(Icons.grid_on), text: "Posts"),
                    Tab(icon: Icon(Icons.play_circle_outline), text: "Reels"),
                    Tab(icon: Icon(Icons.article_outlined), text: "News"),
                  ],
                ),
              ),
            ),
          ],
          body: StreamBuilder<List<PostModel>>(
            stream: FirestoreService().getPostsByUserStream(user?.uid ?? ''),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "Error loading posts: ${snapshot.error}",
                      style: const TextStyle(color: AppColors.primaryRed, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryRed),
                );
              }

              final allItems = snapshot.data ?? [];

              // Filter for different tabs
              final posts = allItems.where((p) => p.mediaUrls.isNotEmpty).toList();
              final reels = allItems.where((p) => p.mediaTypes.contains('video')).toList();
              final writtenNews = allItems.where((p) => p.mediaUrls.isEmpty).toList();

              return TabBarView(
                children: [
                   _buildGrid(posts, "No posts yet"),
                   _buildGrid(reels, "No reels yet"),
                   _buildList(writtenNews, "No written news yet"),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(List<PostModel> posts, String emptyMessage) {
    if (posts.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: TextStyle(color: Colors.white.withOpacity(0.5))),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) => _PostGridItem(post: posts[index]),
    );
  }

  Widget _buildList(List<PostModel> posts, String emptyMessage) {
    if (posts.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: TextStyle(color: Colors.white.withOpacity(0.5))),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: posts.length,
      itemBuilder: (context, index) => PostCard(
        username: posts[index].authorName,
        authorPhotoUrl: posts[index].authorPhotoUrl,
        content: posts[index].content,
        mediaUrls: posts[index].mediaUrls,
        mediaTypes: posts[index].mediaTypes,
        aiScore: (posts[index].credibilityScore * 100).toInt(),
        realPercent: posts[index].realVotes,
        fakePercent: posts[index].fakeVotes,
        notSurePercent: posts[index].notSureVotes,
        time: _formatTime(posts[index].createdAt),
        category: posts[index].category,
        onDelete: () => _deletePostWithConfirmation(context, posts[index]),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final Duration diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 7) {
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.deepBlack,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

class _PostGridItem extends StatelessWidget {
  final PostModel post;

  const _PostGridItem({required this.post});

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    await _deletePostWithConfirmation(context, post);
  }

  @override
  Widget build(BuildContext context) {
    final hasMedia = post.mediaUrls.isNotEmpty;
    final isVideo =
        hasMedia && post.mediaTypes.isNotEmpty && post.mediaTypes[0] == 'video';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text("Post")),
              body: SingleChildScrollView(
                child: PostCard(
                  username: post.authorName,
                  authorPhotoUrl: post.authorPhotoUrl,
                  content: post.content,
                  mediaUrls: post.mediaUrls,
                  mediaTypes: post.mediaTypes,
                  aiScore: (post.credibilityScore * 100).toInt(),
                  realPercent: post.realVotes,
                  fakePercent: post.fakeVotes,
                  notSurePercent: post.notSureVotes,
                  time: "just now",
                  category: post.category,
                ),
              ),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceBlack,
          border: Border.all(
              color: AppColors.borderGray.withOpacity(0.1), width: 0.5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasMedia)
              Image.network(
                post.mediaUrls[0],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image, color: AppColors.textGray),
                ),
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    post.content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
            if (isVideo)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.play_circle_outline,
                    color: Colors.white,
                    size: 22,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 4)]),
              ),
            if (post.mediaUrls.length > 1 && !isVideo)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.copy,
                    color: Colors.white,
                    size: 18,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 4)]),
              ),
            Positioned(
              bottom: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _showDeleteConfirmation(context),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _deletePostWithConfirmation(
    BuildContext context, PostModel post) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceBlack,
      title: const Text("Delete Post?", style: TextStyle(color: Colors.white)),
      content: const Text("This action cannot be undone.",
          style: TextStyle(color: AppColors.textGray)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel", style: TextStyle(color: AppColors.textGray)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Delete", style: TextStyle(color: AppColors.primaryRed)),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    try {
      // 1. Delete from Firestore (also handles stats)
      await FirestoreService().deletePost(post.id);

      // 2. Delete from Supabase Storage
      for (final url in post.mediaUrls) {
        final path = _extractStoragePath(url);
        if (path.isNotEmpty) {
          await StorageService().deleteFile(path);
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Post deleted")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Error deleting: $e"),
              backgroundColor: AppColors.falseRed),
        );
      }
    }
  }
}

String _extractStoragePath(String url) {
  try {
    if (url.contains('/post_media/')) {
      return url.split('/post_media/').last;
    }
  } catch (e) {
    debugPrint("Error extracting storage path: $e");
  }
  return "";
}

