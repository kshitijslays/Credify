import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class CredibilityMeter extends StatelessWidget {
  final double score; // 0.0 to 1.0

  const CredibilityMeter({super.key, required this.score});

  Color get _color {
    if (score >= 0.75) return AppColors.credibleGreen;
    if (score >= 0.5) return AppColors.neutralYellow;
    if (score >= 0.25) return AppColors.suspiciousOrange;
    return AppColors.falseRed;
  }

  String get _label {
    if (score >= 0.75) return 'Credible';
    if (score >= 0.5) return 'Uncertain';
    if (score >= 0.25) return 'Suspicious';
    return 'Likely False';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceBlack,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Credibility Score",
                style: TextStyle(
                  color: AppColors.textGray,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _label,
                  style: TextStyle(
                    color: _color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score,
              minHeight: 6,
              backgroundColor: AppColors.subtleGray,
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "${(score * 100).toInt()}%",
            style: TextStyle(
              color: _color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
