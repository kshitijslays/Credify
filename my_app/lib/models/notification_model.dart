import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  upvote,
  downvote,
  comment,
  follow,
  aiResult,
  mention,
}

class NotificationModel {
  final String id;
  final String userId;
  final String fromUserId;
  final String fromUserName;
  final String? fromUserPhotoUrl;
  final NotificationType type;
  final String message;
  final String? targetId;
  final String? targetType;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserPhotoUrl,
    required this.type,
    required this.message,
    this.targetId,
    this.targetType,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    return NotificationModel(
      id: docId,
      userId: map['userId'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      fromUserName: map['fromUserName'] ?? '',
      fromUserPhotoUrl: map['fromUserPhotoUrl'],
      type: NotificationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => NotificationType.comment,
      ),
      message: map['message'] ?? '',
      targetId: map['targetId'],
      targetType: map['targetType'],
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'fromUserPhotoUrl': fromUserPhotoUrl,
      'type': type.name,
      'message': message,
      'targetId': targetId,
      'targetType': targetType,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
