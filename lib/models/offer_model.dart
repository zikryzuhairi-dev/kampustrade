import 'package:cloud_firestore/cloud_firestore.dart';

class OfferModel {
  final String id;
  final String listingId;
  final String listingTitle;
  final double listingPrice;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final double offeredPrice;
  final String note;
  final String status; // 'Pending', 'Accepted', 'Completed', 'Declined'
  final String handoverCode; // 4-digit PIN generated when seller accepts
  final bool buyerRated;
  final bool sellerRated;
  final DateTime? completedAt;
  final DateTime createdAt;

  OfferModel({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.listingPrice,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.offeredPrice,
    this.note = '',
    this.status = 'Pending',
    this.handoverCode = '',
    this.buyerRated = false,
    this.sellerRated = false,
    this.completedAt,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'offerId': id,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'listingPrice': listingPrice,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'offeredPrice': offeredPrice,
      'note': note,
      'status': status,
      'handoverCode': handoverCode,
      'buyerRated': buyerRated,
      'sellerRated': sellerRated,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory OfferModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return OfferModel(
      id: doc.id,
      listingId: (data['listingId'] ?? '').toString(),
      listingTitle: (data['listingTitle'] ?? '').toString(),
      listingPrice: (data['listingPrice'] as num?)?.toDouble() ?? 0.0,
      buyerId: (data['buyerId'] ?? '').toString(),
      buyerName: (data['buyerName'] ?? 'Student Buyer').toString(),
      sellerId: (data['sellerId'] ?? '').toString(),
      sellerName: (data['sellerName'] ?? 'Student Seller').toString(),
      offeredPrice: (data['offeredPrice'] as num?)?.toDouble() ?? 0.0,
      note: (data['note'] ?? '').toString(),
      status: (data['status'] ?? 'Pending').toString(),
      handoverCode: (data['handoverCode'] ?? '').toString(),
      buyerRated: data['buyerRated'] == true,
      sellerRated: data['sellerRated'] == true,
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
