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

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  // ─── Posts ───────────────────────────────────────
  Future<String> createPost(PostModel post) async {
    final doc = await _db.collection('posts').add(post.toMap());
    return doc.id;
  }

  Stream<List<PostModel>> getPostsStream() {
    return _db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap(doc.data(), doc.id))
            .toList());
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
    await _db.collection('posts').doc(postId).delete();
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
}
