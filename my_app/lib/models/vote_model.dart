import 'package:cloud_firestore/cloud_firestore.dart';

enum VoteType { upvote, downvote }

class VoteModel {
  final String id;
  final String userId;
  final String targetId; // postId or reelId
  final String targetType; // 'post', 'reel', or 'comment'
  final VoteType voteType;
  final DateTime createdAt;

  VoteModel({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.targetType,
    required this.voteType,
    required this.createdAt,
  });

  factory VoteModel.fromMap(Map<String, dynamic> map, String docId) {
    return VoteModel(
      id: docId,
      userId: map['userId'] ?? '',
      targetId: map['targetId'] ?? '',
      targetType: map['targetType'] ?? 'post',
      voteType: map['voteType'] == 'upvote' ? VoteType.upvote : VoteType.downvote,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'targetId': targetId,
      'targetType': targetType,
      'voteType': voteType == VoteType.upvote ? 'upvote' : 'downvote',
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
