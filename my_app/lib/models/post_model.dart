import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;
  final String content;
  final String? imageUrl;
  final String? sourceUrl;
  final String category;
  final int upvotes;
  final int downvotes;
  final double credibilityScore;
  final String? aiAnalysis;
  final List<String> tags;
  final int commentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl,
    required this.content,
    this.imageUrl,
    this.sourceUrl,
    this.category = 'General',
    this.upvotes = 0,
    this.downvotes = 0,
    this.credibilityScore = 0.0,
    this.aiAnalysis,
    this.tags = const [],
    this.commentCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, String docId) {
    return PostModel(
      id: docId,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPhotoUrl: map['authorPhotoUrl'],
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      sourceUrl: map['sourceUrl'],
      category: map['category'] ?? 'General',
      upvotes: map['upvotes'] ?? 0,
      downvotes: map['downvotes'] ?? 0,
      credibilityScore: (map['credibilityScore'] ?? 0.0).toDouble(),
      aiAnalysis: map['aiAnalysis'],
      tags: List<String>.from(map['tags'] ?? []),
      commentCount: map['commentCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'content': content,
      'imageUrl': imageUrl,
      'sourceUrl': sourceUrl,
      'category': category,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'credibilityScore': credibilityScore,
      'aiAnalysis': aiAnalysis,
      'tags': tags,
      'commentCount': commentCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
