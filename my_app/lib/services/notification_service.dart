import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Send a notification to a user
  Future<void> sendNotification({
    required String toUserId,
    required String fromUserId,
    required String fromUserName,
    String? fromUserPhotoUrl,
    required NotificationType type,
    required String message,
    String? targetId,
    String? targetType,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: toUserId,
      fromUserId: fromUserId,
      fromUserName: fromUserName,
      fromUserPhotoUrl: fromUserPhotoUrl,
      type: type,
      message: message,
      targetId: targetId,
      targetType: targetType,
      createdAt: DateTime.now(),
    );

    await _db.collection('notifications').add(notification.toMap());
  }

  /// Mark all notifications for a user as read
  Future<void> markAllAsRead(String userId) async {
    final batch = _db.batch();
    final snapshots = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in snapshots.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  /// Get unread notification count
  Stream<int> getUnreadCount(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Delete old notifications (older than 30 days)
  Future<void> cleanupOldNotifications(String userId) async {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final batch = _db.batch();
    final snapshots = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('createdAt',
            isLessThan: Timestamp.fromDate(thirtyDaysAgo))
        .get();

    for (final doc in snapshots.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}
