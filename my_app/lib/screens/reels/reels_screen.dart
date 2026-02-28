import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../theme/colors.dart';

class ReelsScreen extends StatefulWidget {
  final bool isActive;

  const ReelsScreen({super.key, this.isActive = true});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final List<Map<String, dynamic>> _dummyReels = [
    {
      "username": "Rahul",
      "caption": "Breaking: Is this viral claim about 5G towers true? 📡",
      "videoUrl":
          "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      "aiScore": 25,
      "real": 10,
      "fake": 80,
      "notSure": 10,
      "comments": 56,
    },
    {
      "username": "Ananya",
      "caption": "Fact check: New health discovery backed by WHO ✅",
      "videoUrl":
          "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
      "aiScore": 85,
      "real": 75,
      "fake": 10,
      "notSure": 15,
      "comments": 340,
    },
    {
      "username": "Vikram",
      "caption": "This claim about the economy is making rounds 🤔",
      "videoUrl":
          "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      "aiScore": 52,
      "real": 30,
      "fake": 40,
      "notSure": 30,
      "comments": 180,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepBlack,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: _dummyReels.length,
        itemBuilder: (context, index) {
          final reel = _dummyReels[index];
          return _ReelPage(
            videoUrl: reel["videoUrl"] as String,
            username: reel["username"] as String,
            caption: reel["caption"] as String,
            aiScore: reel["aiScore"] as int,
            realPercent: reel["real"] as int,
            fakePercent: reel["fake"] as int,
            notSurePercent: reel["notSure"] as int,
            comments: reel["comments"] as int,
            isActive: widget.isActive,
          );
        },
      ),
    );
  }
}

class _ReelPage extends StatefulWidget {
  final String videoUrl;
  final String username;
  final String caption;
  final int aiScore;
  final int realPercent;
  final int fakePercent;
  final int notSurePercent;
  final int comments;
  final bool isActive;

  const _ReelPage({
    required this.videoUrl,
    required this.username,
    required this.caption,
    required this.aiScore,
    required this.realPercent,
    required this.fakePercent,
    required this.notSurePercent,
    required this.comments,
    this.isActive = true,
  });

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  late VideoPlayerController _controller;
  bool _isPlaying = true;
  bool _userPaused = false; // tracks if user manually paused
  String? _selectedVote;

  Color get _scoreColor {
    if (widget.aiScore >= 70) return AppColors.credibleGreen;
    if (widget.aiScore >= 40) return AppColors.neutralYellow;
    return AppColors.falseRed;
  }

  String get _scoreLabel {
    if (widget.aiScore >= 70) return 'Credible';
    if (widget.aiScore >= 40) return 'Uncertain';
    return 'Likely False';
  }

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {});
        _controller.setLooping(true);
        // Only auto-play if the Reels tab is currently active
        if (widget.isActive) {
          _controller.play();
        } else {
          _isPlaying = false;
        }
      });
  }

  @override
  void didUpdateWidget(covariant _ReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive && !_userPaused) {
        _controller.play();
        setState(() => _isPlaying = true);
      } else if (!widget.isActive) {
        _controller.pause();
        setState(() => _isPlaying = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
        _userPaused = true;
      } else {
        _controller.play();
        _isPlaying = true;
        _userPaused = false;
      }
    });
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  Widget _sidebarButton(IconData icon, IconData activeIcon, String label, String value, Color color, String voteType) {
    final isSelected = _selectedVote == voteType;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedVote = (_selectedVote == voteType) ? null : voteType;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.3) : color.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(isSelected ? activeIcon : icon, color: color, size: 26),
            ),
            const SizedBox(height: 2),
            Text(value,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                  color: isSelected ? color : Colors.white,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video
          _controller.value.isInitialized
              ? Center(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryRed,
                  ),
                ),

          // Play/Pause icon overlay
          if (!_isPlaying)
            Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(16),
                child: const Icon(Icons.play_arrow,
                    color: Colors.white, size: 48),
              ),
            ),

          // Right sidebar actions
          Positioned(
            right: 12,
            bottom: 120,
            child: Column(
              children: [
                // AI Score badge
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _scoreColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: _scoreColor, width: 2),
                  ),
                  child: Text(
                    "${widget.aiScore}",
                    style: TextStyle(
                      color: _scoreColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(_scoreLabel,
                    style: TextStyle(color: _scoreColor, fontSize: 10)),
                const SizedBox(height: 20),

                // Real
                _sidebarButton(
                  Icons.check_circle_outline,
                  Icons.check_circle,
                  "Real",
                  "${widget.realPercent}%",
                  AppColors.credibleGreen,
                  'real',
                ),
                const SizedBox(height: 16),

                // Fake
                _sidebarButton(
                  Icons.cancel_outlined,
                  Icons.cancel,
                  "Fake",
                  "${widget.fakePercent}%",
                  AppColors.falseRed,
                  'fake',
                ),
                const SizedBox(height: 16),

                // Not Sure
                _sidebarButton(
                  Icons.help_outline,
                  Icons.help,
                  "Not Sure",
                  "${widget.notSurePercent}%",
                  AppColors.neutralYellow,
                  'notSure',
                ),
                const SizedBox(height: 20),

                // Comment
                IconButton(
                  icon: const Icon(Icons.comment_outlined,
                      color: Colors.white, size: 28),
                  onPressed: () {},
                ),
                Text(_formatCount(widget.comments),
                    style:
                        const TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(height: 12),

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
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.surfaceBlack,
                      child: Text(
                        widget.username[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primaryRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "@${widget.username.toLowerCase()}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.caption,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Top gradient for status bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).padding.top + 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Bottom gradient
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
