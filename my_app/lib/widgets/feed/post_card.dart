import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../theme/colors.dart';

class PostCard extends StatefulWidget {
  final String username;
  final String? authorPhotoUrl;
  final String content;
  final List<String> mediaUrls;
  final List<String> mediaTypes;
  final int aiScore;
  final int realPercent;
  final int fakePercent;
  final int notSurePercent;
  final String time;
  final String? category;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.username,
    this.authorPhotoUrl,
    required this.content,
    this.mediaUrls = const [],
    this.mediaTypes = const [],
    required this.aiScore,
    required this.realPercent,
    required this.fakePercent,
    required this.notSurePercent,
    required this.time,
    this.category,
    this.onDelete,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  String? _selectedVote;
  int _currentMediaPage = 0;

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

  void _vote(String type) {
    setState(() {
      _selectedVote = (_selectedVote == type) ? null : type;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.surfaceBlack,
                  backgroundImage: widget.authorPhotoUrl != null
                      ? NetworkImage(widget.authorPhotoUrl!)
                      : null,
                  child: widget.authorPhotoUrl == null
                      ? Text(
                          widget.username.isNotEmpty
                              ? widget.username[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (widget.category != null &&
                              widget.category!.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceBlack,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  widget.category!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textGray,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        widget.time,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // AI Score badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _scoreColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _scoreColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, size: 14, color: _scoreColor),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.aiScore}%",
                        style: TextStyle(
                          color: _scoreColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onDelete != null)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert,
                        color: AppColors.textGray, size: 20),
                    padding: EdgeInsets.zero,
                    onSelected: (value) {
                      if (value == 'delete') widget.onDelete!();
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                color: AppColors.primaryRed, size: 20),
                            SizedBox(width: 8),
                            Text('Delete',
                                style:
                                    TextStyle(color: AppColors.primaryRed)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Content
            if (widget.content.isNotEmpty)
              Text(
                widget.content,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.4),
              ),

            // Media carousel
            if (widget.mediaUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildMediaCarousel(),
            ],

            const SizedBox(height: 12),

            // Vote percentages bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: [
                  if (widget.realPercent > 0)
                    Expanded(
                      flex: widget.realPercent,
                      child: Container(
                          height: 6, color: AppColors.credibleGreen),
                    ),
                  if (widget.notSurePercent > 0)
                    Expanded(
                      flex: widget.notSurePercent,
                      child:
                          Container(height: 6, color: AppColors.neutralYellow),
                    ),
                  if (widget.fakePercent > 0)
                    Expanded(
                      flex: widget.fakePercent,
                      child: Container(height: 6, color: AppColors.falseRed),
                    ),
                  if (widget.realPercent == 0 &&
                      widget.fakePercent == 0 &&
                      widget.notSurePercent == 0)
                    Expanded(
                      child: Container(height: 6, color: AppColors.borderGray),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Poll / Vote buttons
            Row(
              children: [
                Expanded(
                  child: _pollButton(
                    label: "Real",
                    percent: widget.realPercent,
                    icon: Icons.check_circle_outline,
                    activeIcon: Icons.check_circle,
                    color: AppColors.credibleGreen,
                    voteType: 'real',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _pollButton(
                    label: "Fake",
                    percent: widget.fakePercent,
                    icon: Icons.cancel_outlined,
                    activeIcon: Icons.cancel,
                    color: AppColors.falseRed,
                    voteType: 'fake',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _pollButton(
                    label: "Not Sure",
                    percent: widget.notSurePercent,
                    icon: Icons.help_outline,
                    activeIcon: Icons.help,
                    color: AppColors.neutralYellow,
                    voteType: 'notSure',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Comment row
            Row(
              children: [
                const Icon(Icons.comment_outlined,
                    color: AppColors.textGray, size: 18),
                const SizedBox(width: 6),
                const Text("Comment",
                    style:
                        TextStyle(color: AppColors.textGray, fontSize: 13)),
                const Spacer(),
                const Icon(Icons.share_outlined,
                    color: AppColors.textGray, size: 18),
                const SizedBox(width: 6),
                const Text("Share",
                    style:
                        TextStyle(color: AppColors.textGray, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaCarousel() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 280,
            child: PageView.builder(
              itemCount: widget.mediaUrls.length,
              onPageChanged: (i) => setState(() => _currentMediaPage = i),
              itemBuilder: (context, index) {
                final url = widget.mediaUrls[index];
                final type = index < widget.mediaTypes.length
                    ? widget.mediaTypes[index]
                    : 'image';

                if (type == 'video') {
                  return _VideoThumbnail(videoUrl: url);
                }

                return Image.network(
                  url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded /
                                progress.expectedTotalBytes!
                            : null,
                        color: AppColors.primaryRed,
                        strokeWidth: 2,
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceBlack,
                    child: const Center(
                      child: Icon(Icons.broken_image,
                          color: AppColors.textGray, size: 40),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Dot indicators
        if (widget.mediaUrls.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.mediaUrls.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentMediaPage ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _currentMediaPage
                      ? AppColors.primaryRed
                      : AppColors.borderGray,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pollButton({
    required String label,
    required int percent,
    required IconData icon,
    required IconData activeIcon,
    required Color color,
    required String voteType,
  }) {
    final isSelected = _selectedVote == voteType;

    return GestureDetector(
      onTap: () => _vote(voteType),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : AppColors.surfaceBlack,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : AppColors.borderGray,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? color : AppColors.textGray,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              "$percent%",
              style: TextStyle(
                color: isSelected ? color : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textGray,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline video player for feed cards
class _VideoThumbnail extends StatefulWidget {
  final String videoUrl;
  const _VideoThumbnail({required this.videoUrl});

  @override
  State<_VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<_VideoThumbnail> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (_controller.value.isPlaying) {
            _controller.pause();
            _isPlaying = false;
          } else {
            _controller.play();
            _isPlaying = true;
          }
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            )
          else
            Container(
              color: AppColors.surfaceBlack,
              child: const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primaryRed, strokeWidth: 2),
              ),
            ),
          if (!_isPlaying)
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow,
                    color: Colors.white, size: 36),
              ),
            ),
          // Video badge
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam, color: Colors.white, size: 14),
                  SizedBox(width: 2),
                  Text("Video",
                      style: TextStyle(color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
