import 'package:cloud_firestore/cloud_firestore.dart';

class ReputationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Points awarded for different actions
  static const int postCreatedPoints = 5;
  static const int receivedUpvotePoints = 2;
  static const int receivedDownvotePoints = -1;
  static const int commentPoints = 1;
  static const int crediblePostBonus = 10;
  static const int falsePostPenalty = -15;

  /// Update user reputation
  Future<void> updateReputation(String userId, int pointsDelta) async {
    await _db.collection('users').doc(userId).update({
      'reputationScore': FieldValue.increment(pointsDelta),
    });
  }

  /// Award points for creating a post
  Future<void> onPostCreated(String userId) async {
    await updateReputation(userId, postCreatedPoints);
    await _db.collection('users').doc(userId).update({
      'totalPosts': FieldValue.increment(1),
    });
  }

  /// Award/deduct points for receiving a vote
  Future<void> onVoteReceived(String userId, bool isUpvote) async {
    final points = isUpvote ? receivedUpvotePoints : receivedDownvotePoints;
    await updateReputation(userId, points);
    await _db.collection('users').doc(userId).update({
      'totalVotes': FieldValue.increment(1),
    });
  }

  /// Award points for commenting
  Future<void> onCommentCreated(String userId) async {
    await updateReputation(userId, commentPoints);
  }

  /// Bonus/penalty based on AI credibility result
  Future<void> onAiVerdict(String userId, String verdict) async {
    switch (verdict) {
      case 'credible':
        await updateReputation(userId, crediblePostBonus);
        break;
      case 'false':
        await updateReputation(userId, falsePostPenalty);
        break;
      default:
        break;
    }
  }

  /// Get reputation level label
  static String getReputationLevel(int score) {
    if (score >= 500) return 'Trusted Verifier';
    if (score >= 200) return 'Credible Contributor';
    if (score >= 50) return 'Active Member';
    if (score >= 0) return 'New Member';
    return 'Under Review';
  }
}
