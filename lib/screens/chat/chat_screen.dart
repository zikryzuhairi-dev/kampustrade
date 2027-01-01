import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/scam_shield.dart';
import '../../models/chat_model.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/make_offer_sheet.dart';
import '../../widgets/safety_widgets.dart';
import '../../widgets/custom_app_bar_button.dart';

class ChatScreen extends StatefulWidget {
  final ChatRoomModel chatRoom;

  const ChatScreen({super.key, required this.chatRoom});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.activeChatId = widget.chatRoom.chatId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markRead();
    });
  }

  void _markRead() {
    if (!mounted) return;
    final myUid = context.read<AuthProvider>().currentUid;
    if (myUid != null) {
      context.read<ChatProvider>().markChatAsRead(
            chatId: widget.chatRoom.chatId,
            myUid: myUid,
          );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    if (NotificationService.instance.activeChatId == widget.chatRoom.chatId) {
      NotificationService.instance.activeChatId = null;
    }
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // AI-assisted: Google Antigravity, see AI Log #4 & #6
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final alert = ScamShield.analyzeMessage(text);
    if (alert.isFlagged) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: alert.level == ScamRiskLevel.high
                    ? AppColors.dangerRed
                    : AppColors.warningAmber,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(alert.title)),
            ],
          ),
          content: Text(
            '${alert.message}\n\nAre you sure you want to send this message?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text('Edit Message'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              child: const Text('Send Anyway', maxLines: 1, softWrap: false),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }

    final auth = context.read<AuthProvider>();
    final uid = auth.currentUid;
    final rawName = auth.currentUser?.fullName.trim() ?? '';
    final senderName = rawName.isNotEmpty ? rawName : 'Verified Student';
    if (uid == null) return;

    final recipientId = widget.chatRoom.peerUidFor(uid);
    _messageController.clear();

    try {
      await context.read<ChatProvider>().sendMessage(
            chatId: widget.chatRoom.chatId,
            senderId: uid,
            senderName: senderName,
            recipientId: recipientId,
            text: text,
          );
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send message: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _openListingDetail() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final listing = await context
        .read<ListingProvider>()
        .getListingById(widget.chatRoom.listingId);
    if (!mounted) return;
    if (listing != null) {
      navigator.pushNamed(AppRoutes.detail, arguments: listing);
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('This listing is no longer available.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final myUid = auth.currentUid ?? '';
    final peerName = widget.chatRoom.peerNameFor(myUid);
    final peerUid = widget.chatRoom.peerUidFor(myUid);
    final isPeerBlocked = auth.isUserBlocked(peerUid);
    final isBuyer = myUid == widget.chatRoom.buyerId;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priceText =
        'RM${widget.chatRoom.listingPrice.toStringAsFixed(widget.chatRoom.listingPrice % 1 == 0 ? 0 : 2)}';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const StitchBackButton(),
        title: Column(
          children: [
            const Text('Seller Chat', style: TextStyle(fontSize: 16)),
            Text(
              peerName,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: StitchAppBarButton(
              icon: Icons.flag_outlined,
              tooltip: 'Report or Block User',
              onPressed: () {
                showReportScamSheet(
                  context: context,
                  targetType: 'user',
                  targetId: widget.chatRoom.chatId,
                  targetUserId: peerUid,
                  targetLabel: peerName,
                );
              },
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              // Pinned Anti-Scam Safe-Zone Shield Banner
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: isDark
                    ? AppColors.darkSurfaceSubtle
                    : AppColors.lagoonWash,
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: AppColors.priceColor(isDark),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Campus Safety: Never transfer deposits before meeting at a Safe-Zone. Use the 4-digit Meetup PIN.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Pinned Item Strip
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _openListingDetail,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          ListingImage(
                            imageUrl: widget.chatRoom.listingImageUrl,
                            category: 'Electronics',
                            type: ListingType.goods,
                            width: 48,
                            height: 48,
                            borderRadius: 10,
                            iconSize: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.chatRoom.listingTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '$priceText • Tap to view',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.priceColor(isDark),
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: AppColors.numericFeatures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isBuyer)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(88, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              onPressed: () {
                                showMakeOfferSheet(
                                  context: context,
                                  listingId: widget.chatRoom.listingId,
                                  listingTitle: widget.chatRoom.listingTitle,
                                  listingPrice: widget.chatRoom.listingPrice,
                                  sellerId: widget.chatRoom.sellerId,
                                  sellerName: widget.chatRoom.sellerName,
                                );
                              },
                              child: const Text(
                                'Make Offer',
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Real-Time Messages Stream
              Expanded(
                child: StreamBuilder<List<ChatMessageModel>>(
                  stream: context
                      .read<ChatProvider>()
                      .messagesStream(widget.chatRoom.chatId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 10),
                            Text('Loading conversation...'),
                          ],
                        ),
                      );
                    }

                    final messages = snapshot.data ?? [];
                    if (messages.length != _lastMessageCount) {
                      _lastMessageCount = messages.length;
                      _scrollToBottom();
                      if (messages.isNotEmpty &&
                          messages.last.senderId != myUid) {
                        _markRead();
                      }
                    }

                    if (messages.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Say hi to ask about item condition or campus meetup time.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.senderId == myUid;
                        final timeStr = DateFormat('h:mm a').format(msg.sentAt);
                        // AI-assisted: Google Antigravity, see AI Log #6
                        final scamAlert = ScamShield.analyzeMessage(msg.text);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.sizeOf(context).width * 0.74,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? AppColors.lagoonTeal
                                      : (isDark
                                          ? AppColors.darkSurface
                                          : AppColors.surfaceWhite),
                                  border: isMe
                                      ? null
                                      : Border.all(
                                          color:
                                              theme.colorScheme.outlineVariant,
                                        ),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                                    bottomRight: Radius.circular(isMe ? 4 : 16),
                                  ),
                                ),
                                child: Text(
                                  msg.text,
                                  style: TextStyle(
                                    color: isMe
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                    fontSize: 14,
                                    height: 1.42,
                                  ),
                                ),
                              ),
                              if (scamAlert.isFlagged) ...[
                                const SizedBox(height: 5),
                                Container(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.sizeOf(context).width * 0.78,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scamAlert.level == ScamRiskLevel.high
                                        ? AppColors.dangerRed
                                            .withValues(alpha: isDark ? 0.22 : 0.10)
                                        : AppColors.popMarigoldSoft,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: scamAlert.level == ScamRiskLevel.high
                                          ? AppColors.destructiveColor(isDark)
                                          : AppColors.popMarigold,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        size: 15,
                                        color: scamAlert.level ==
                                                ScamRiskLevel.high
                                            ? AppColors.destructiveColor(isDark)
                                            : AppColors.popMarigoldShadow,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '${scamAlert.title}: ${scamAlert.message}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            fontSize: 11.5,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  timeStr,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontFeatures: AppColors.numericFeatures,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Bottom Message Input Bar (or Unblock prompt if peer blocked)
              SafeArea(
                child: isPeerBlocked
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          border: Border(
                            top: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'You blocked $peerName.',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () =>
                                  context.read<AuthProvider>().unblockUser(peerUid),
                              child: const Text('Unblock'),
                            ),
                          ],
                        ),
                      )
                    : Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      top: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: 2000,
                          buildCounter: (
                            _, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) =>
                              null,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(
                                color: theme.colorScheme.primary,
                                width: 1.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Send message',
                        child: Material(
                          color: AppColors.popColor(isDark),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _sendMessage,
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: Icon(
                                Icons.send_rounded,
                                color: AppColors.popForeground(isDark),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
