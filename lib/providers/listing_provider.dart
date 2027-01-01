import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/listing_model.dart';
import '../models/safety_models.dart';

class ListingProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Stream<List<ListingModel>> get listingsStream {
    return _firestore
        .collection('listings')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ListingModel.fromFirestore(doc))
            .toList());
  }

  Stream<ListingModel?> listingStream(String listingId) {
    return _firestore
        .collection('listings')
        .doc(listingId)
        .snapshots()
        .map((doc) => doc.exists ? ListingModel.fromFirestore(doc) : null);
  }

  Future<ListingModel?> getListingById(String listingId) async {
    if (listingId.isEmpty) return null;
    final doc = await _firestore.collection('listings').doc(listingId).get();
    if (!doc.exists) return null;
    return ListingModel.fromFirestore(doc);
  }

  Stream<List<ListingModel>> myListingsStream(String sellerId) {
    return _firestore
        .collection('listings')
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ListingModel.fromFirestore(doc))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addListing({
    required String sellerId,
    required String sellerName,
    required String title,
    required String description,
    required double price,
    required ListingType type,
    required String category,
    required String condition,
    required String meetupZone,
    String imageUrl = '',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final safeSellerName = sellerName.trim().isNotEmpty
          ? sellerName.trim()
          : 'Verified Student';
      final docRef = _firestore.collection('listings').doc();
      final newListing = ListingModel(
        id: docRef.id,
        sellerId: sellerId,
        sellerName: safeSellerName,
        title: title.trim(),
        description: description.trim(),
        category: category,
        type: type,
        price: price,
        condition: condition,
        meetupZone: meetupZone,
        imageUrl: imageUrl.trim(),
        status: 'Available',
        isFeatured: false,
        createdAt: DateTime.now(),
      );

      await docRef.set(newListing.toMap());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateListing({
    required String listingId,
    required String title,
    required String description,
    required double price,
    required ListingType type,
    required String category,
    required String condition,
    required String meetupZone,
    required String imageUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('listings').doc(listingId).update({
        'title': title.trim(),
        'description': description.trim(),
        'price': price,
        'listingType': type == ListingType.goods ? 'Goods' : 'Service',
        'type': type.name,
        'category': category,
        'condition': condition,
        'meetupZone': meetupZone,
        'imageUrl': imageUrl.trim(),
      });
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates listing status between 'Available', 'Reserved', and 'Sold'.
  /// Credits the seller's SDG 8 metrics once when transitioning to 'Sold'.
  Future<void> updateListingStatus({
    required ListingModel listing,
    required String newStatus,
    bool recordSdg8Sale = false,
  }) async {
    final batch = _firestore.batch();
    final listingRef = _firestore.collection('listings').doc(listing.id);

    batch.update(listingRef, {
      'status': newStatus,
      'isAvailable': newStatus == 'Available',
    });

    if (recordSdg8Sale && newStatus == 'Sold' && listing.status != 'Sold') {
      final sellerRef = _firestore.collection('users').doc(listing.sellerId);
      batch.set(
        sellerRef,
        {
          'totalEarned': FieldValue.increment(listing.price),
          'completedTrades': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }

  /// Records a DuitNow QR / e-Wallet receipt transaction and activates
  /// a 7-day Featured Ad boost on the listing atomically.
  // AI-assisted: Google Antigravity, see AI Log #4
  Future<void> boostListingWithReceipt({
    required ListingModel listing,
    required String sellerId,
    required String sellerName,
    required String paymentMethod,
    required String referenceCode,
    required String receiptRef,
    required String receiptImageData,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final until =
          now.add(const Duration(days: AppConstants.featuredAdDays));
      final safeSellerName = sellerName.trim().isNotEmpty
          ? sellerName.trim()
          : 'Verified Student';

      final txRef = _firestore.collection('boost_transactions').doc();
      final tx = BoostTransactionModel(
        id: txRef.id,
        listingId: listing.id,
        listingTitle: listing.title,
        sellerId: sellerId,
        sellerName: safeSellerName,
        amountRm: AppConstants.featuredAdPriceRm,
        durationDays: AppConstants.featuredAdDays,
        paymentMethod: paymentMethod,
        referenceCode: referenceCode.trim(),
        receiptRef: receiptRef.trim(),
        receiptImageData: receiptImageData.trim(),
        status: 'Verified',
        expiresAt: until,
        createdAt: now,
      );

      final batch = _firestore.batch();
      batch.set(txRef, tx.toMap());
      batch.update(_firestore.collection('listings').doc(listing.id), {
        'isFeatured': true,
        'featuredUntil': Timestamp.fromDate(until),
      });
      await batch.commit();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteListing(String listingId) async {
    await _firestore.collection('listings').doc(listingId).delete();
  }
}
