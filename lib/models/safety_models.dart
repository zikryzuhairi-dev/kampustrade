import 'package:cloud_firestore/cloud_firestore.dart';

// AI-assisted: Google Antigravity, see AI Log #6
class ReportModel {
  final String id;
  final String reporterId;
  final String reporterName;
  final String targetType; // 'listing' or 'user'
  final String targetId;
  final String targetUserId;
  final String reason;
  final String details;
  final String status; // 'Open'
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.targetType,
    required this.targetId,
    required this.targetUserId,
    required this.reason,
    this.details = '',
    this.status = 'Open',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reportId': id,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'targetType': targetType,
      'targetId': targetId,
      'targetUserId': targetUserId,
      'reason': reason,
      'details': details,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class ReviewModel {
  final String id;
  final String offerId;
  final String listingId;
  final String listingTitle;
  final String reviewerId;
  final String reviewerName;
  final String revieweeId;
  final String role; // 'buyer' or 'seller'
  final int rating; // 1..5
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.offerId,
    required this.listingId,
    required this.listingTitle,
    required this.reviewerId,
    required this.reviewerName,
    required this.revieweeId,
    required this.role,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reviewId': id,
      'offerId': offerId,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'revieweeId': revieweeId,
      'role': role,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return ReviewModel(
      id: doc.id,
      offerId: (data['offerId'] ?? '').toString(),
      listingId: (data['listingId'] ?? '').toString(),
      listingTitle: (data['listingTitle'] ?? 'Campus Trade').toString(),
      reviewerId: (data['reviewerId'] ?? '').toString(),
      reviewerName: (data['reviewerName'] ?? 'Verified Student').toString(),
      revieweeId: (data['revieweeId'] ?? '').toString(),
      role: (data['role'] ?? 'buyer').toString(),
      rating: (data['rating'] as num?)?.toInt() ?? 5,
      comment: (data['comment'] ?? '').toString(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class BoostTransactionModel {
  final String id;
  final String listingId;
  final String listingTitle;
  final String sellerId;
  final String sellerName;
  final double amountRm;
  final int durationDays;
  final String paymentMethod;
  final String referenceCode;
  final String receiptRef;
  final String receiptImageData;
  final String status; // 'Verified'
  final DateTime expiresAt;
  final DateTime createdAt;

  BoostTransactionModel({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.sellerId,
    required this.sellerName,
    required this.amountRm,
    required this.durationDays,
    required this.paymentMethod,
    required this.referenceCode,
    required this.receiptRef,
    required this.receiptImageData,
    this.status = 'Verified',
    required this.expiresAt,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'transactionId': id,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'amountRm': amountRm,
      'durationDays': durationDays,
      'paymentMethod': paymentMethod,
      'referenceCode': referenceCode,
      'receiptRef': receiptRef,
      'receiptImageData': receiptImageData,
      'status': status,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
