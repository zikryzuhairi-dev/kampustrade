import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/utils/scam_shield.dart';
import '../models/listing_model.dart';
import '../models/offer_model.dart';

class OfferProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Stream<List<OfferModel>> incomingOffersStream(String sellerId) {
    return _firestore
        .collection('offers')
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snapshot) {
      final offers =
          snapshot.docs.map((doc) => OfferModel.fromFirestore(doc)).toList();
      offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return offers;
    });
  }

  Stream<int> pendingIncomingCountStream(String sellerId) {
    return incomingOffersStream(sellerId).map(
      (offers) => offers
          .where((o) => o.status == 'Pending' || o.status == 'Accepted')
          .length,
    );
  }

  Stream<List<OfferModel>> outgoingOffersStream(String buyerId) {
    return _firestore
        .collection('offers')
        .where('buyerId', isEqualTo: buyerId)
        .snapshots()
        .map((snapshot) {
      final offers =
          snapshot.docs.map((doc) => OfferModel.fromFirestore(doc)).toList();
      offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return offers;
    });
  }

  Future<bool> hasPendingOffer({
    required String listingId,
    required String buyerId,
  }) async {
    final snap = await _firestore
        .collection('offers')
        .where('buyerId', isEqualTo: buyerId)
        .get();
    return snap.docs.any((doc) {
      final data = doc.data();
      return data['listingId'] == listingId &&
          (data['status'] == 'Pending' || data['status'] == 'Accepted');
    });
  }

  Future<void> submitOffer({
    required ListingModel listing,
    required String buyerId,
    required String buyerName,
    required double offeredPrice,
    String note = '',
  }) async {
    await submitOfferFromChat(
      listingId: listing.id,
      listingTitle: listing.title,
      listingPrice: listing.price,
      sellerId: listing.sellerId,
      sellerName: listing.sellerName,
      buyerId: buyerId,
      buyerName: buyerName,
      offeredPrice: offeredPrice,
      note: note,
    );
  }

  Future<void> submitOfferFromChat({
    required String listingId,
    required String listingTitle,
    required double listingPrice,
    required String sellerId,
    required String sellerName,
    required String buyerId,
    required String buyerName,
    required double offeredPrice,
    String note = '',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final alreadyPending = await hasPendingOffer(
        listingId: listingId,
        buyerId: buyerId,
      );
      if (alreadyPending) {
        throw Exception(
          'You already have an active offer on this listing. Check My Hub > Offers.',
        );
      }

      final safeBuyerName =
          buyerName.trim().isNotEmpty ? buyerName.trim() : 'Student Buyer';
      final safeSellerName =
          sellerName.trim().isNotEmpty ? sellerName.trim() : 'Verified Student';

      final docRef = _firestore.collection('offers').doc();
      final offer = OfferModel(
        id: docRef.id,
        listingId: listingId,
        listingTitle: listingTitle,
        listingPrice: listingPrice,
        buyerId: buyerId,
        buyerName: safeBuyerName,
        sellerId: sellerId,
        sellerName: safeSellerName,
        offeredPrice: offeredPrice,
        note: note.trim(),
        status: 'Pending',
        handoverCode: '',
        createdAt: DateTime.now(),
      );

      await docRef.set(offer.toMap());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> withdrawOffer(String offerId) async {
    await _firestore.collection('offers').doc(offerId).delete();
  }

  /// Accepts or declines a pending incoming offer.
  /// Accepting reserves the listing and generates a secret 4-digit Meetup PIN
  /// shown to the buyer; SDG 8 metrics unlock once the seller verifies the PIN
  /// in person at the campus Safe-Zone meetup.
  // AI-assisted: Google Antigravity, see AI Log #4 & #6
  Future<void> respondToOffer({
    required OfferModel offer,
    required String newStatus, // 'Accepted' or 'Declined'
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final batch = _firestore.batch();
      final offerRef = _firestore.collection('offers').doc(offer.id);

      if (newStatus == 'Accepted' && offer.status == 'Pending') {
        final handoverPin = ScamShield.generateHandoverCode();
        batch.update(offerRef, {
          'status': 'Accepted',
          'handoverCode': handoverPin,
        });

        if (offer.listingId.isNotEmpty) {
          final listingRef =
              _firestore.collection('listings').doc(offer.listingId);
          final listingDoc = await listingRef.get();
          if (listingDoc.exists &&
              listingDoc.data()?['sellerId'] == offer.sellerId) {
            batch.update(
              listingRef,
              {'status': 'Reserved', 'isAvailable': false},
            );
          }

          // Decline competing pending offers for the same listing.
          final competing = await _firestore
              .collection('offers')
              .where('sellerId', isEqualTo: offer.sellerId)
              .get();
          for (final doc in competing.docs) {
            final data = doc.data();
            if (doc.id != offer.id &&
                data['listingId'] == offer.listingId &&
                data['status'] == 'Pending') {
              batch.update(doc.reference, {'status': 'Declined'});
            }
          }
        }
      } else {
        batch.update(offerRef, {'status': newStatus});
      }

      await batch.commit();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Two-party Safe-Zone Handover confirmation.
  /// Seller enters the buyer's secret 4-digit PIN to finalize the trade,
  /// mark the listing Sold, update SDG 8 metrics, and unlock mutual ratings.
  // AI-assisted: Google Antigravity, see AI Log #6
  Future<void> confirmMeetupHandover({
    required OfferModel offer,
    required String enteredCode,
  }) async {
    final cleaned = enteredCode.trim();
    if (offer.status != 'Accepted') {
      throw Exception('Only accepted offers awaiting meetup can be confirmed.');
    }
    if (offer.handoverCode.isEmpty || cleaned != offer.handoverCode) {
      throw Exception(
        'Incorrect 4-digit Handover PIN. Ask the buyer at the campus meetup to confirm their code.',
      );
    }

    _isLoading = true;
    notifyListeners();

    try {
      final batch = _firestore.batch();
      final offerRef = _firestore.collection('offers').doc(offer.id);
      batch.update(offerRef, {
        'status': 'Completed',
        'completedAt': Timestamp.fromDate(DateTime.now()),
      });

      if (offer.listingId.isNotEmpty) {
        final listingRef =
            _firestore.collection('listings').doc(offer.listingId);
        final listingDoc = await listingRef.get();
        if (listingDoc.exists &&
            listingDoc.data()?['sellerId'] == offer.sellerId) {
          batch.update(
            listingRef,
            {'status': 'Sold', 'isAvailable': false},
          );
        }
      }

      final sellerRef = _firestore.collection('users').doc(offer.sellerId);
      batch.set(
        sellerRef,
        {
          'totalEarned': FieldValue.increment(offer.offeredPrice),
          'completedTrades': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );

      if (offer.buyerId.isNotEmpty && offer.buyerId != offer.sellerId) {
        final buyerRef = _firestore.collection('users').doc(offer.buyerId);
        final buyerDoc = await buyerRef.get();
        if (buyerDoc.exists) {
          batch.update(
            buyerRef,
            {'completedTrades': FieldValue.increment(1)},
          );
        }
      }

      await batch.commit();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
