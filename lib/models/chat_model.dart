import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String chatId;
  final String listingId;
  final String listingTitle;
  final double listingPrice;
  final String listingImageUrl;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final List<String> participants;
  final String lastMessage;
  final String lastSenderId;
  final List<String> unreadBy;
  final DateTime updatedAt;

  ChatRoomModel({
    required this.chatId,
    required this.listingId,
    required this.listingTitle,
    required this.listingPrice,
    this.listingImageUrl = '',
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.participants,
    this.lastMessage = '',
    this.lastSenderId = '',
    this.unreadBy = const [],
    required this.updatedAt,
  });

  String peerNameFor(String myUid) {
    return myUid == buyerId ? sellerName : buyerName;
  }

  String peerUidFor(String myUid) {
    return myUid == buyerId ? sellerId : buyerId;
  }

  bool isUnreadFor(String myUid) {
    return unreadBy.contains(myUid);
  }

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'listingPrice': listingPrice,
      'listingImageUrl': listingImageUrl,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'unreadBy': unreadBy,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ChatRoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawParticipants = data['participants'];
    final participantsList = rawParticipants is List
        ? rawParticipants.map((e) => e.toString()).toList()
        : <String>[
            (data['buyerId'] ?? '').toString(),
            (data['sellerId'] ?? '').toString(),
          ];
    final rawUnread = data['unreadBy'];
    final unreadList = rawUnread is List
        ? rawUnread.map((e) => e.toString()).toList()
        : <String>[];

    return ChatRoomModel(
      chatId: doc.id,
      listingId: (data['listingId'] ?? '').toString(),
      listingTitle: (data['listingTitle'] ?? 'Campus Listing').toString(),
      listingPrice: (data['listingPrice'] as num?)?.toDouble() ?? 0.0,
      listingImageUrl: (data['listingImageUrl'] ?? '').toString(),
      buyerId: (data['buyerId'] ?? '').toString(),
      buyerName: (data['buyerName'] ?? 'Buyer').toString(),
      sellerId: (data['sellerId'] ?? '').toString(),
      sellerName: (data['sellerName'] ?? 'Seller').toString(),
      participants: participantsList,
      lastMessage: (data['lastMessage'] ?? '').toString(),
      lastSenderId: (data['lastSenderId'] ?? '').toString(),
      unreadBy: unreadList,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'sentAt': Timestamp.fromDate(sentAt),
    };
  }

  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return ChatMessageModel(
      id: doc.id,
      senderId: (data['senderId'] ?? '').toString(),
      senderName: (data['senderName'] ?? '').toString(),
      text: (data['text'] ?? '').toString(),
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
