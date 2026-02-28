import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';
import '../models/reel_model.dart';
import '../models/notification_model.dart';
import '../models/ai_result_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Users ───────────────────────────────────────
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  // ─── Posts ───────────────────────────────────────
  Future<String> createPost(PostModel post) async {
    final doc = await _db.collection('posts').add(post.toMap());
    return doc.id;
  }

  Stream<List<PostModel>> getPostsStream() {
    print("Fetching all posts stream...");
    return _db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print("Received ${snapshot.docs.length} posts from Firestore");
          return snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList();
        });
  }

  Stream<List<PostModel>> getPostsByUserStream(String userId) {
    print("Fetching posts for user: $userId");
    return _db
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print("Received ${snapshot.docs.length} posts for user $userId");
          return snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList();
        });
  }

  Future<PostModel?> getPost(String postId) async {
    final doc = await _db.collection('posts').doc(postId).get();
    if (doc.exists) {
      return PostModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    await _db.collection('posts').doc(postId).update(data);
  }

  Future<void> deletePost(String postId) async {
    // Get post data first to find media URLs for deletion
    final post = await getPost(postId);
    await _db.collection('posts').doc(postId).delete();
    
    // Decrement user's post count
    if (post != null) {
      await decrementUserPosts(post.authorId);
      
      // Return media URLs so caller can delete from storage
      for (final url in post.mediaUrls) {
        // We'll handle storage deletion in the UI or a wrapper
        print("Ready to delete media: $url");
      }
    }
  }

  // ─── Comments ────────────────────────────────────
  Future<String> addComment(CommentModel comment) async {
    final doc = await _db.collection('comments').add(comment.toMap());
    return doc.id;
  }

  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _db
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ─── Reels ──────────────────────────────────────
  Future<String> createReel(ReelModel reel) async {
    final doc = await _db.collection('reels').add(reel.toMap());
    return doc.id;
  }

  Stream<List<ReelModel>> getReelsStream() {
    return _db
        .collection('reels')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReelModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ─── Notifications ──────────────────────────────
  Future<void> addNotification(NotificationModel notification) async {
    await _db.collection('notifications').add(notification.toMap());
  }

  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  // ─── AI Results ─────────────────────────────────
  Future<void> saveAiResult(AiResultModel result) async {
    await _db.collection('aiResults').doc(result.postId).set(result.toMap());
  }

  Future<AiResultModel?> getAiResult(String postId) async {
    final doc = await _db.collection('aiResults').doc(postId).get();
    if (doc.exists) {
      return AiResultModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // ─── Voting ─────────────────────────────────────
  /// Vote on a post. Prevents duplicate votes using a transaction.
  /// [voteType] should be 'real', 'fake', or 'not_sure'.
  Future<void> votePost({
    required String postId,
    required String userId,
    required String voteType,
  }) async {
    final voteRef = _db
        .collection('posts')
        .doc(postId)
        .collection('votes')
        .doc(userId);

    final postRef = _db.collection('posts').doc(postId);

    await _db.runTransaction((transaction) async {
      final voteDoc = await transaction.get(voteRef);
      final postDoc = await transaction.get(postRef);

      if (!postDoc.exists) return;

      Map<String, dynamic> postData = postDoc.data()!;

      int real = postData['realVotes'] ?? 0;
      int fake = postData['fakeVotes'] ?? 0;
      int notSure = postData['notSureVotes'] ?? 0;

      if (!voteDoc.exists) {
        if (voteType == 'real') real++;
        if (voteType == 'fake') fake++;
        if (voteType == 'not_sure') notSure++;

        transaction.set(voteRef, {
          "vote": voteType,
          "createdAt": Timestamp.now(),
        });
      }

      transaction.update(postRef, {
        "realVotes": real,
        "fakeVotes": fake,
        "notSureVotes": notSure,
      });
    });
  }

  /// Vote on a reel. Prevents duplicate votes using a transaction.
  /// [voteType] should be 'real', 'fake', or 'not_sure'.
  Future<void> voteReel({
    required String reelId,
    required String userId,
    required String voteType,
  }) async {
    final voteRef = _db
        .collection('reels')
        .doc(reelId)
        .collection('votes')
        .doc(userId);

    final reelRef = _db.collection('reels').doc(reelId);

    await _db.runTransaction((transaction) async {
      final voteDoc = await transaction.get(voteRef);
      final reelDoc = await transaction.get(reelRef);

      if (!reelDoc.exists) return;

      Map<String, dynamic> reelData = reelDoc.data()!;

      int real = reelData['realVotes'] ?? 0;
      int fake = reelData['fakeVotes'] ?? 0;
      int notSure = reelData['notSureVotes'] ?? 0;

      if (!voteDoc.exists) {
        if (voteType == 'real') real++;
        if (voteType == 'fake') fake++;
        if (voteType == 'not_sure') notSure++;

        transaction.set(voteRef, {
          "vote": voteType,
          "createdAt": Timestamp.now(),
        });
      }

      transaction.update(reelRef, {
        "realVotes": real,
        "fakeVotes": fake,
        "notSureVotes": notSure,
      });
    });
  }

  // ─── Reel Comments ──────────────────────────────
  Future<String> addReelComment(CommentModel comment) async {
    final doc = await _db
        .collection('reels')
        .doc(comment.postId)
        .collection('comments')
        .add(comment.toMap());

    return doc.id;
  }

  // ─── User Stats (Reputation) ────────────────────
  Future<void> incrementUserPosts(String userId) async {
    await _db.collection('users').doc(userId).set({
      "postsCount": FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> incrementUserReels(String userId) async {
    await _db.collection('users').doc(userId).set({
      "reelsCount": FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> decrementUserPosts(String userId) async {
    await _db.collection('users').doc(userId).set({
      "postsCount": FieldValue.increment(-1),
    }, SetOptions(merge: true));
  }
}
