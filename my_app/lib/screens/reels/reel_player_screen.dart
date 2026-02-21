import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/reels/reel_video_player.dart';
import '../../widgets/feed/vote_buttons.dart';

class ReelPlayerScreen extends StatelessWidget {
  final String reelId;

  const ReelPlayerScreen({super.key, required this.reelId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepBlack,
      body: Stack(
        children: [
          // Video player placeholder
          const Center(
            child: ReelVideoPlayer(videoUrl: ''),
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Right sidebar actions
          Positioned(
            right: 12,
            bottom: 120,
            child: Column(
              children: [
                // Upvote
                IconButton(
                  icon: const Icon(Icons.arrow_upward,
                      color: Colors.white, size: 28),
                  onPressed: () {},
                ),
                const Text("0",
                    style: TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(height: 16),
                // Downvote
                IconButton(
                  icon: const Icon(Icons.arrow_downward,
                      color: Colors.white, size: 28),
                  onPressed: () {},
                ),
                const Text("0",
                    style: TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(height: 16),
                // Comment
                IconButton(
                  icon: const Icon(Icons.comment_outlined,
                      color: Colors.white, size: 28),
                  onPressed: () {
                    // TODO: Open reel comments
                  },
                ),
                const Text("0",
                    style: TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(height: 16),
                // Share
                IconButton(
                  icon: const Icon(Icons.share_outlined,
                      color: Colors.white, size: 28),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Bottom info
          Positioned(
            left: 16,
            bottom: 32,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "@username",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Reel caption goes here...",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
