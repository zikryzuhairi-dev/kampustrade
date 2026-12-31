import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/scam_shield.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String matricId;
  final String phone;
  final String photoBase64;
  final double totalEarned;
  final int completedTrades;
  final List<String> savedListingIds;
  final bool isEmailVerified;
  final double ratingSum;
  final int ratingCount;
  final List<String> blockedUserIds;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.matricId,
    required this.phone,
    this.photoBase64 = '',
    this.totalEarned = 0.0,
    this.completedTrades = 0,
    this.savedListingIds = const [],
    this.isEmailVerified = false,
    this.ratingSum = 0.0,
    this.ratingCount = 0,
    this.blockedUserIds = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isCampusEmail => ScamShield.isCampusEmail(email);

  double get averageRating => ratingCount > 0 ? (ratingSum / ratingCount) : 0.0;

  String get trustBadgeLabel {
    if (isEmailVerified && ratingCount >= 2 && averageRating >= 4.5) {
      return 'Trusted Student';
    }
    if (isEmailVerified && isCampusEmail) {
      return 'Campus Verified';
    }
    if (isEmailVerified) {
      return 'Email Verified';
    }
    return isCampusEmail ? 'Campus Student' : 'Unverified Email';
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? matricId,
    String? phone,
    String? photoBase64,
    double? totalEarned,
    int? completedTrades,
    List<String>? savedListingIds,
    bool? isEmailVerified,
    double? ratingSum,
    int? ratingCount,
    List<String>? blockedUserIds,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      matricId: matricId ?? this.matricId,
      phone: phone ?? this.phone,
      photoBase64: photoBase64 ?? this.photoBase64,
      totalEarned: totalEarned ?? this.totalEarned,
      completedTrades: completedTrades ?? this.completedTrades,
      savedListingIds: savedListingIds ?? this.savedListingIds,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'campusId': matricId,
      'matricId': matricId,
      'phone': phone,
      'photoBase64': photoBase64,
      'totalEarned': totalEarned,
      'completedTrades': completedTrades,
      'savedListingIds': savedListingIds,
      'isEmailVerified': isEmailVerified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'blockedUserIds': blockedUserIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    final rawSaved = map['savedListingIds'];
    final savedList = rawSaved is List
        ? rawSaved.map((e) => e.toString()).toList()
        : <String>[];
    final rawBlocked = map['blockedUserIds'];
    final blockedList = rawBlocked is List
        ? rawBlocked.map((e) => e.toString()).toList()
        : <String>[];

    return UserModel(
      uid: documentId,
      fullName: (map['fullName'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      matricId: (map['matricId'] ?? map['campusId'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      photoBase64: (map['photoBase64'] ?? '').toString(),
      totalEarned: (map['totalEarned'] as num?)?.toDouble() ?? 0.0,
      completedTrades: (map['completedTrades'] as num?)?.toInt() ?? 0,
      savedListingIds: savedList,
      isEmailVerified: map['isEmailVerified'] == true,
      ratingSum: (map['ratingSum'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      blockedUserIds: blockedList,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
