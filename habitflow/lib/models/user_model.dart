import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool isPremium;
  final String subscriptionPlan; // 'free', 'monthly', 'yearly'
  final DateTime? subscriptionExpiresAt;
  final int xp;
  final int level;
  final List<String> unlockedBadges;
  final DateTime createdAt;
  final bool onboardingComplete;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.photoUrl,
    this.isPremium = false,
    this.subscriptionPlan = 'free',
    this.subscriptionExpiresAt,
    this.xp = 0,
    this.level = 1,
    this.unlockedBadges = const [],
    required this.createdAt,
    this.onboardingComplete = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isPremium': isPremium,
      'subscriptionPlan': subscriptionPlan,
      'subscriptionExpiresAt': subscriptionExpiresAt != null
          ? Timestamp.fromDate(subscriptionExpiresAt!)
          : null,
      'xp': xp,
      'level': level,
      'unlockedBadges': unlockedBadges,
      'createdAt': Timestamp.fromDate(createdAt),
      'onboardingComplete': onboardingComplete,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoUrl: map['photoUrl'],
      isPremium: map['isPremium'] ?? false,
      subscriptionPlan: map['subscriptionPlan'] ?? 'free',
      subscriptionExpiresAt: map['subscriptionExpiresAt'] != null
          ? (map['subscriptionExpiresAt'] as Timestamp).toDate()
          : null,
      xp: map['xp'] ?? 0,
      level: map['level'] ?? 1,
      unlockedBadges: List<String>.from(map['unlockedBadges'] ?? []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      onboardingComplete: map['onboardingComplete'] ?? false,
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? isPremium,
    String? subscriptionPlan,
    DateTime? subscriptionExpiresAt,
    int? xp,
    int? level,
    List<String>? unlockedBadges,
    DateTime? createdAt,
    bool? onboardingComplete,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isPremium: isPremium ?? this.isPremium,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpiresAt:
          subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
      createdAt: createdAt ?? this.createdAt,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}
