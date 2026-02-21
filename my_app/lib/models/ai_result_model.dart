import 'package:cloud_firestore/cloud_firestore.dart';

class AiResultModel {
  final String id;
  final String postId;
  final double credibilityScore;
  final String summary;
  final String verdict; // 'credible', 'uncertain', 'misleading', 'false'
  final List<String> sources;
  final List<String> flags;
  final String? explanation;
  final DateTime analyzedAt;

  AiResultModel({
    required this.id,
    required this.postId,
    required this.credibilityScore,
    required this.summary,
    required this.verdict,
    this.sources = const [],
    this.flags = const [],
    this.explanation,
    required this.analyzedAt,
  });

  factory AiResultModel.fromMap(Map<String, dynamic> map, String docId) {
    return AiResultModel(
      id: docId,
      postId: map['postId'] ?? '',
      credibilityScore: (map['credibilityScore'] ?? 0.0).toDouble(),
      summary: map['summary'] ?? '',
      verdict: map['verdict'] ?? 'uncertain',
      sources: List<String>.from(map['sources'] ?? []),
      flags: List<String>.from(map['flags'] ?? []),
      explanation: map['explanation'],
      analyzedAt: (map['analyzedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'credibilityScore': credibilityScore,
      'summary': summary,
      'verdict': verdict,
      'sources': sources,
      'flags': flags,
      'explanation': explanation,
      'analyzedAt': Timestamp.fromDate(analyzedAt),
    };
  }
}
