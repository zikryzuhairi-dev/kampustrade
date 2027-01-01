import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/offer_model.dart';
import '../models/safety_models.dart';

class SafetyProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  /// Submits a scam or safety report. When reporting a listing, increments
  /// `reportCount` once per student so listings flagged by 3+ distinct
  /// students are automatically hidden from public feeds.
  // AI-assisted: Google Antigravity, see AI Log #6
  Future<void> submitReport({
    required String reporterId,
    required String reporterName,
    required String targetType, // 'listing' or 'user'
    required String targetId,
    required String targetUserId,
    required String reason,
    String details = '',
  }) async {
    if (reporterId == targetUserId) {
      throw Exception('You cannot report your own account or listing.');
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final safeReporterName = reporterName.trim().isNotEmpty
          ? reporterName.trim()
          : 'Verified Student';
      final reportRef = _firestore.collection('reports').doc();
      final report = ReportModel(
        id: reportRef.id,
        reporterId: reporterId,
        reporterName: safeReporterName,
        targetType: targetType,
        targetId: targetId,
        targetUserId: targetUserId,
        reason: reason.trim(),
        details: details.trim(),
        createdAt: DateTime.now(),
      );

      final batch = _firestore.batch();
      batch.set(reportRef, report.toMap());

      if (targetType == 'listing' && targetId.isNotEmpty) {
        final listingRef = _firestore.collection('listings').doc(targetId);
        final listingSnap = await listingRef.get();
        if (listingSnap.exists) {
          final data = listingSnap.data() ?? {};
          final rawReported = data['reportedBy'];
          final reportedList = rawReported is List
              ? rawReported.map((e) => e.toString()).toList()
              : <String>[];
          if (reportedList.contains(reporterId)) {
            throw Exception('You have already reported this listing.');
          }
          final prevCount = (data['reportCount'] as num?)?.toInt() ?? 0;
          batch.update(listingRef, {
            'reportCount': prevCount + 1,
            'reportedBy': FieldValue.arrayUnion([reporterId]),
          });
        }
      }

      await batch.commit();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Submits a verified 1-5 star trade review after a Completed meetup trade.
  /// Both buyer and seller can rate each other once per offer.
  // AI-assisted: Google Antigravity, see AI Log #6
  Future<void> submitTradeReview({
    required OfferModel offer,
    required String reviewerId,
    required String reviewerName,
    required int stars,
    String comment = '',
  }) async {
    if (offer.status != 'Completed') {
      throw Exception('You can only rate a completed campus trade.');
    }
    if (stars < 1 || stars > 5) {
      throw Exception('Please select a rating between 1 and 5 stars.');
    }

    final isBuyer = reviewerId == offer.buyerId;
    final isSeller = reviewerId == offer.sellerId;
    if (!isBuyer && !isSeller) {
      throw Exception('Only trade participants can submit a review.');
    }
    if (isBuyer && offer.buyerRated) {
      throw Exception('You have already rated this seller.');
    }
    if (isSeller && offer.sellerRated) {
      throw Exception('You have already rated this buyer.');
    }

    final revieweeId = isBuyer ? offer.sellerId : offer.buyerId;
    final reviewId = '${offer.id}_$reviewerId';
    final safeReviewerName = reviewerName.trim().isNotEmpty
        ? reviewerName.trim()
        : 'Verified Student';

    _isSubmitting = true;
    notifyListeners();

    try {
      final reviewRef = _firestore.collection('reviews').doc(reviewId);
      final review = ReviewModel(
        id: reviewId,
        offerId: offer.id,
        listingId: offer.listingId,
        listingTitle: offer.listingTitle,
        reviewerId: reviewerId,
        reviewerName: safeReviewerName,
        revieweeId: revieweeId,
        role: isBuyer ? 'buyer' : 'seller',
        rating: stars,
        comment: comment.trim(),
        createdAt: DateTime.now(),
      );

      final batch = _firestore.batch();
      batch.set(reviewRef, review.toMap());

      final offerRef = _firestore.collection('offers').doc(offer.id);
      batch.update(offerRef, {
        if (isBuyer) 'buyerRated': true else 'sellerRated': true,
      });

      final revieweeRef = _firestore.collection('users').doc(revieweeId);
      final revieweeDoc = await revieweeRef.get();
      if (revieweeDoc.exists) {
        batch.update(revieweeRef, {
          'ratingSum': FieldValue.increment(stars),
          'ratingCount': FieldValue.increment(1),
        });
      }

      await batch.commit();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Streams verified reviews received by [userId], newest first.
  Stream<List<ReviewModel>> reviewsForUserStream(String userId) {
    return _firestore
        .collection('reviews')
        .where('revieweeId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
