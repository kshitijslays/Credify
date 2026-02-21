import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class VoteButtons extends StatelessWidget {
  final int upvotes;
  final int downvotes;
  final VoidCallback? onUpvote;
  final VoidCallback? onDownvote;

  const VoteButtons({
    super.key,
    required this.upvotes,
    required this.downvotes,
    this.onUpvote,
    this.onDownvote,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Upvote
        InkWell(
          onTap: onUpvote,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderGray),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_upward,
                    color: AppColors.credibleGreen, size: 18),
                const SizedBox(width: 4),
                Text(
                  "$upvotes",
                  style: const TextStyle(
                    color: AppColors.credibleGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Downvote
        InkWell(
          onTap: onDownvote,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderGray),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_downward,
                    color: AppColors.falseRed, size: 18),
                const SizedBox(width: 4),
                Text(
                  "$downvotes",
                  style: const TextStyle(
                    color: AppColors.falseRed,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
