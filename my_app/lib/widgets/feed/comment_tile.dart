import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class CommentTile extends StatelessWidget {
  const CommentTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceBlack,
            child:
                const Icon(Icons.person, color: AppColors.textGray, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      "Username",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "1h ago",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "Comment text goes here...",
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.arrow_upward,
                        size: 14, color: Colors.white.withOpacity(0.4)),
                    const SizedBox(width: 4),
                    Text("0",
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12)),
                    const SizedBox(width: 12),
                    Icon(Icons.arrow_downward,
                        size: 14, color: Colors.white.withOpacity(0.4)),
                    const SizedBox(width: 4),
                    Text("0",
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12)),
                    const SizedBox(width: 16),
                    Text("Reply",
                        style: TextStyle(
                          color: AppColors.primaryRed.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
