import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../models/listing_model.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isSending = false;

  bool get isSending => _isSending;

  String buildChatId({
    required String listingId,
    required String buyerId,
    required String sellerId,
  }) {
    return '${listingId}_${buyerId}_$sellerId';
  }

  // AI-assisted: Google Antigravity, see AI Log #4
  Future<ChatRoomModel> getOrCreateChatRoom({
    required ListingModel listing,
    required String buyerId,
    required String buyerName,
  }) async {
    if (buyerId == listing.sellerId) {
      throw Exception('You cannot start a chat with yourself.');
    }

    final chatId = buildChatId(
      listingId: listing.id,
      buyerId: buyerId,
      sellerId: listing.sellerId,
    );

    // Query only the signed-in user's chats so Firestore rules never evaluate
    // resource.data on a non-existent chat document.
    final existingSnap = await _firestore
        .collection('chats')
        .where('participants', arrayContains: buyerId)
        .get();

    for (final existingDoc in existingSnap.docs) {
      if (existingDoc.id == chatId) {
        return ChatRoomModel.fromFirestore(existingDoc);
      }
    }

    final safeBuyerName =
        buyerName.trim().isNotEmpty ? buyerName.trim() : 'Verified Student';
    final safeSellerName = listing.sellerName.trim().isNotEmpty
        ? listing.sellerName.trim()
        : 'Verified Student';

    final docRef = _firestore.collection('chats').doc(chatId);
    final room = ChatRoomModel(
      chatId: chatId,
      listingId: listing.id,
      listingTitle: listing.title,
      listingPrice: listing.price,
      listingImageUrl: listing.imageUrl,
      buyerId: buyerId,
      buyerName: safeBuyerName,
      sellerId: listing.sellerId,
      sellerName: safeSellerName,
      participants: [buyerId, listing.sellerId],
      lastMessage: 'Started chat about ${listing.title}',
      lastSenderId: buyerId,
      unreadBy: [listing.sellerId],
      updatedAt: DateTime.now(),
    );

    await docRef.set(room.toMap());
    return room;
  }

  Stream<List<ChatRoomModel>> userChatsStream(String uid) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
      final rooms = snapshot.docs
          .map((doc) => ChatRoomModel.fromFirestore(doc))
          .toList();
      rooms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return rooms;
    });
  }

  Stream<int> unreadChatsCountStream(String uid) {
    return userChatsStream(uid).map(
      (rooms) => rooms.where((r) => r.isUnreadFor(uid)).length,
    );
  }

  Stream<List<ChatMessageModel>> messagesStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessageModel.fromFirestore(doc))
            .toList());
  }

  Future<void> markChatAsRead({
    required String chatId,
    required String myUid,
  }) async {
    try {
      await _firestore.collection('chats').doc(chatId).update({
        'unreadBy': FieldValue.arrayRemove([myUid]),
      });
    } catch (_) {
      // Ignore if chat doc hasn't propagated yet.
    }
  }

  // AI-assisted: Google Antigravity, see AI Log #4
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String recipientId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _isSending = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final chatRef = _firestore.collection('chats').doc(chatId);
      final msgRef = chatRef.collection('messages').doc();

      final safeSenderName = senderName.trim().isNotEmpty
          ? senderName.trim()
          : 'Verified Student';
      final message = ChatMessageModel(
        id: msgRef.id,
        senderId: senderId,
        senderName: safeSenderName,
        text: trimmed,
        sentAt: now,
      );

      final batch = _firestore.batch();
      batch.set(msgRef, message.toMap());
      batch.update(chatRef, {
        'lastMessage': trimmed,
        'lastSenderId': senderId,
        'unreadBy': recipientId.isNotEmpty ? [recipientId] : <String>[],
        'updatedAt': Timestamp.fromDate(now),
      });
      await batch.commit();
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}
