import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class PostCard extends StatefulWidget {
  final String username;
  final String content;
  final int aiScore;
  final int realPercent;
  final int fakePercent;
  final int notSurePercent;
  final String time;

  const PostCard({
    super.key,
    required this.username,
    required this.content,
    required this.aiScore,
    required this.realPercent,
    required this.fakePercent,
    required this.notSurePercent,
    required this.time,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  String? _selectedVote; // 'real', 'fake', or 'notSure'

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
                  child: Text(
                    widget.username[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14,
                        ),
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
              ],
            ),
            const SizedBox(height: 12),

            // Content
            Text(
              widget.content,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 12),

            // Vote percentages bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: [
                  Expanded(
                    flex: widget.realPercent,
                    child: Container(
                      height: 6,
                      color: AppColors.credibleGreen,
                    ),
                  ),
                  Expanded(
                    flex: widget.notSurePercent,
                    child: Container(
                      height: 6,
                      color: AppColors.neutralYellow,
                    ),
                  ),
                  Expanded(
                    flex: widget.fakePercent,
                    child: Container(
                      height: 6,
                      color: AppColors.falseRed,
                    ),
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
                Icon(Icons.comment_outlined,
                    color: AppColors.textGray, size: 18),
                const SizedBox(width: 6),
                const Text("Comment",
                    style:
                        TextStyle(color: AppColors.textGray, fontSize: 13)),
                const Spacer(),
                Icon(Icons.share_outlined,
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
