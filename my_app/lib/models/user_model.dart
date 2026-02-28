import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? username;
  final String? photoUrl;
  final String? bio;
  final int reputationScore;
  final int postsCount;
  final int reelsCount;
  final int totalVotes;
  final List<String> followers;
  final List<String> following;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.username,
    this.photoUrl,
    this.bio,
    this.reputationScore = 0,
    this.postsCount = 0,
    this.reelsCount = 0,
    this.totalVotes = 0,
    this.followers = const [],
    this.following = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  int get followersCount => followers.length;
  int get followingCount => following.length;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      username: map['username'],
      photoUrl: map['photoUrl'],
      bio: map['bio'],
      reputationScore: map['reputationScore'] ?? 0,
      postsCount: map['postsCount'] ?? map['totalPosts'] ?? 0,
      reelsCount: map['reelsCount'] ?? 0,
      totalVotes: map['totalVotes'] ?? 0,
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'username': username,
      'photoUrl': photoUrl,
      'bio': bio,
      'reputationScore': reputationScore,
      'postsCount': postsCount,
      'reelsCount': reelsCount,
      'totalVotes': totalVotes,
      'followers': followers,
      'following': following,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserModel copyWith({
    String? displayName,
    String? username,
    String? photoUrl,
    String? bio,
    int? reputationScore,
    int? postsCount,
    int? reelsCount,
    int? totalVotes,
    List<String>? followers,
    List<String>? following,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      reputationScore: reputationScore ?? this.reputationScore,
      postsCount: postsCount ?? this.postsCount,
      reelsCount: reelsCount ?? this.reelsCount,
      totalVotes: totalVotes ?? this.totalVotes,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
