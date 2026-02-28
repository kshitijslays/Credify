import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/colors.dart';
import '../../services/reputation_service.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    return StreamBuilder<UserModel?>(
      stream: firestoreService.getUserStream(user?.uid ?? ''),
      builder: (context, snapshot) {
        final userData = snapshot.data;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Avatar
              CircleAvatar(
                radius: 45,
                backgroundColor: AppColors.surfaceBlack,
                backgroundImage: userData?.photoUrl != null
                    ? NetworkImage(userData!.photoUrl!)
                    : null,
                child: userData?.photoUrl == null
                    ? const Icon(Icons.person, size: 45, color: AppColors.textGray)
                    : null,
              ),
              const SizedBox(height: 12),

              // Name
              Text(
                userData?.displayName ?? "Anonymous",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "@${userData?.username ?? 'user'}",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 8),

              // Reputation badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ReputationService.getReputationLevel(userData?.reputationScore ?? 0),
                  style: const TextStyle(
                    color: AppColors.primaryRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statItem("Posts", "${userData?.postsCount ?? 0}"),
                  _divider(),
                  _statItem("Followers", "${userData?.followersCount ?? 0}"),
                  _divider(),
                  _statItem("Following", "${userData?.followingCount ?? 0}"),
                  _divider(),
                  _statItem("Score", "${userData?.reputationScore ?? 0}"),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textGray,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 30,
      width: 0.5,
      color: AppColors.borderGray,
    );
  }
}
