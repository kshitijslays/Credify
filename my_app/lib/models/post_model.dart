import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;
  final String content;
  final List<String> mediaUrls;
  final List<String> mediaTypes; // 'image' or 'video'
  final String? sourceUrl;
  final String category;
  final int realVotes;
  final int fakeVotes;
  final int notSureVotes;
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
    this.mediaUrls = const [],
    this.mediaTypes = const [],
    this.sourceUrl,
    this.category = 'General',
    this.realVotes = 0,
    this.fakeVotes = 0,
    this.notSureVotes = 0,
    this.credibilityScore = 0.0,
    this.aiAnalysis,
    this.tags = const [],
    this.commentCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, String docId) {
    // Backward compat: if old post has single imageUrl, wrap it in a list
    List<String> urls = List<String>.from(map['mediaUrls'] ?? []);
    List<String> types = List<String>.from(map['mediaTypes'] ?? []);
    if (urls.isEmpty && map['imageUrl'] != null && (map['imageUrl'] as String).isNotEmpty) {
      urls = [map['imageUrl']];
      types = ['image'];
    }

    return PostModel(
      id: docId,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPhotoUrl: map['authorPhotoUrl'],
      content: map['content'] ?? '',
      mediaUrls: urls,
      mediaTypes: types,
      sourceUrl: map['sourceUrl'],
      category: map['category'] ?? 'General',
      realVotes: map['realVotes'] ?? 0,
      fakeVotes: map['fakeVotes'] ?? 0,
      notSureVotes: map['notSureVotes'] ?? 0,
      credibilityScore: (map['credibilityScore'] ?? 0.0).toDouble(),
      aiAnalysis: map['aiAnalysis'],
      tags: List<String>.from(map['tags'] ?? []),
      commentCount: map['commentCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'content': content,
      'mediaUrls': mediaUrls,
      'mediaTypes': mediaTypes,
      'sourceUrl': sourceUrl,
      'category': category,
      'realVotes': realVotes,
      'fakeVotes': fakeVotes,
      'notSureVotes': notSureVotes,
      'credibilityScore': credibilityScore,
      'aiAnalysis': aiAnalysis,
      'tags': tags,
      'commentCount': commentCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
