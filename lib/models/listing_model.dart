import 'package:cloud_firestore/cloud_firestore.dart';

enum ListingType { goods, service }

extension ListingTypeLabel on ListingType {
  String get displayLabel => this == ListingType.goods ? 'Goods' : 'Service';
}

class ListingModel {
  static const int autoHideReportThreshold = 3;

  final String id;
  final String sellerId;
  final String sellerName;
  final String title;
  final String description;
  final String category;
  final ListingType type;
  final double price;
  final String condition;
  final String meetupZone;
  final String imageUrl;
  final String status; // 'Available', 'Reserved', 'Sold'
  final bool isFeatured;
  final DateTime? featuredUntil;
  final int reportCount;
  final List<String> reportedBy;
  final DateTime createdAt;

  ListingModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.price,
    this.condition = 'Good',
    this.meetupZone = 'Library Safe-Zone (PSNZ)',
    this.imageUrl = '',
    this.status = 'Available',
    this.isFeatured = false,
    this.featuredUntil,
    this.reportCount = 0,
    this.reportedBy = const [],
    required this.createdAt,
  });

  bool get isAvailable => status == 'Available';

  bool get isAutoHidden => reportCount >= autoHideReportThreshold;

  bool get isActivelyFeatured {
    if (!isFeatured) return false;
    if (featuredUntil == null) return true;
    return featuredUntil!.isAfter(DateTime.now());
  }

  Map<String, dynamic> toMap() {
    return {
      'listingId': id,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'title': title,
      'description': description,
      'category': category,
      'listingType': type == ListingType.goods ? 'Goods' : 'Service',
      'type': type.name,
      'price': price,
      'condition': condition,
      'meetupZone': meetupZone,
      'imageUrl': imageUrl,
      'status': status,
      'isAvailable': status == 'Available',
      'isFeatured': isFeatured,
      'featuredUntil':
          featuredUntil != null ? Timestamp.fromDate(featuredUntil!) : null,
      'reportCount': reportCount,
      'reportedBy': reportedBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ListingModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawType =
        (data['listingType'] ?? data['type'] ?? 'goods').toString().toLowerCase();
    final parsedType =
        rawType == 'service' ? ListingType.service : ListingType.goods;

    String parsedStatus = (data['status'] ?? '').toString();
    if (parsedStatus.isEmpty) {
      final legacyAvailable = data['isAvailable'];
      parsedStatus = (legacyAvailable == false) ? 'Sold' : 'Available';
    }

    final rawReportedBy = data['reportedBy'];
    final reportedList = rawReportedBy is List
        ? rawReportedBy.map((e) => e.toString()).toList()
        : <String>[];

    return ListingModel(
      id: doc.id,
      sellerId: (data['sellerId'] ?? '').toString(),
      sellerName: (data['sellerName'] ?? 'Verified Student').toString(),
      title: (data['title'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      category: (data['category'] ?? 'Electronics').toString(),
      type: parsedType,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      condition: (data['condition'] ??
              (parsedType == ListingType.service ? 'Service Session' : 'Good'))
          .toString(),
      meetupZone: (data['meetupZone'] ?? 'Library Safe-Zone (PSNZ)').toString(),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      status: parsedStatus,
      isFeatured: data['isFeatured'] == true,
      featuredUntil: (data['featuredUntil'] as Timestamp?)?.toDate(),
      reportCount: (data['reportCount'] as num?)?.toInt() ?? 0,
      reportedBy: reportedList,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
