import 'package:cloud_firestore/cloud_firestore.dart';

class ReelModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;
  final String videoUrl;
  final String? thumbnailUrl;
  final String caption;
  final String? sourceUrl;
  final int upvotes;
  final int downvotes;
  final double credibilityScore;
  final String? aiAnalysis;
  final List<String> tags;
  final int commentCount;
  final int viewCount;
  final DateTime createdAt;

  ReelModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl,
    required this.videoUrl,
    this.thumbnailUrl,
    required this.caption,
    this.sourceUrl,
    this.upvotes = 0,
    this.downvotes = 0,
    this.credibilityScore = 0.0,
    this.aiAnalysis,
    this.tags = const [],
    this.commentCount = 0,
    this.viewCount = 0,
    required this.createdAt,
  });

  factory ReelModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReelModel(
      id: docId,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPhotoUrl: map['authorPhotoUrl'],
      videoUrl: map['videoUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'],
      caption: map['caption'] ?? '',
      sourceUrl: map['sourceUrl'],
      upvotes: map['upvotes'] ?? 0,
      downvotes: map['downvotes'] ?? 0,
      credibilityScore: (map['credibilityScore'] ?? 0.0).toDouble(),
      aiAnalysis: map['aiAnalysis'],
      tags: List<String>.from(map['tags'] ?? []),
      commentCount: map['commentCount'] ?? 0,
      viewCount: map['viewCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'caption': caption,
      'sourceUrl': sourceUrl,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'credibilityScore': credibilityScore,
      'aiAnalysis': aiAnalysis,
      'tags': tags,
      'commentCount': commentCount,
      'viewCount': viewCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
