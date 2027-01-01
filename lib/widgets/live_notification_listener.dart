import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/services/notification_service.dart';
import '../core/theme/app_theme.dart';
import '../models/chat_model.dart';
import '../models/offer_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/offer_provider.dart';
import '../providers/theme_provider.dart';

/// Listens to real-time Firestore chat & offer streams for the signed-in user.
/// Whenever a new chat message or offer event arrives (and Push Notifications
/// are enabled in Settings), triggers both:
/// 1. A native Android heads-up status-bar notification (sound + vibration)
/// 2. A tappable in-app floating alert banner (works on both Android & Web)
// AI-assisted: Google Antigravity, see AI Log #4
class LiveNotificationListener extends StatefulWidget {
  final Widget child;
  final VoidCallback? onOpenOffersTab;

  const LiveNotificationListener({
    super.key,
    required this.child,
    this.onOpenOffersTab,
  });

  @override
  State<LiveNotificationListener> createState() =>
      _LiveNotificationListenerState();
}

class _LiveNotificationListenerState extends State<LiveNotificationListener> {
  String? _listeningUid;
  StreamSubscription<List<ChatRoomModel>>? _chatSub;
  StreamSubscription<List<OfferModel>>? _incomingOfferSub;
  StreamSubscription<List<OfferModel>>? _outgoingOfferSub;

  bool _chatsSeeded = false;
  bool _incomingSeeded = false;
  bool _outgoingSeeded = false;

  final Map<String, DateTime> _knownChatTimes = {};
  final Map<String, String> _knownIncomingOfferStatus = {};
  final Map<String, String> _knownOutgoingOfferStatus = {};

  OverlayEntry? _bannerEntry;
  Timer? _bannerTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthProvider>().currentUid;
    if (uid != _listeningUid) {
      _restartListeners(uid);
    }
  }

  void _restartListeners(String? uid) {
    _cancelListeners();
    _listeningUid = uid;
    if (uid == null || uid.isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    final offerProvider = context.read<OfferProvider>();

    if (context.read<ThemeProvider>().pushNotificationsEnabled) {
      NotificationService.instance.requestPermission();
    }

    // 1. Real-time Chat Messages Listener
    _chatSub = chatProvider.userChatsStream(uid).listen(
      (rooms) {
        if (!_chatsSeeded) {
          for (final room in rooms) {
            _knownChatTimes[room.chatId] = room.updatedAt;
          }
          _chatsSeeded = true;
          return;
        }

        for (final room in rooms) {
          final prevTime = _knownChatTimes[room.chatId];
          final isNewer = prevTime == null || room.updatedAt.isAfter(prevTime);
          _knownChatTimes[room.chatId] = room.updatedAt;

          if (!isNewer) continue;
          if (room.lastSenderId == uid || !room.isUnreadFor(uid)) continue;
          if (NotificationService.instance.activeChatId == room.chatId) {
            continue;
          }

          final peer = room.peerNameFor(uid);
          _dispatchNotification(
            icon: Icons.chat_bubble_rounded,
            title: 'New message from $peer',
            body: '${room.listingTitle}: ${room.lastMessage}',
            actionLabel: 'Reply',
            onAction: () {
              if (!mounted) return;
              Navigator.pushNamed(context, AppRoutes.chat, arguments: room);
            },
          );
        }
      },
      onError: (_) {},
    );

    // 2. Real-time Incoming Offers Listener (Seller)
    _incomingOfferSub = offerProvider.incomingOffersStream(uid).listen(
      (offers) {
        if (!_incomingSeeded) {
          for (final o in offers) {
            _knownIncomingOfferStatus[o.id] = o.status;
          }
          _incomingSeeded = true;
          return;
        }

        for (final offer in offers) {
          final prev = _knownIncomingOfferStatus[offer.id];
          _knownIncomingOfferStatus[offer.id] = offer.status;

          if (prev == null && offer.status == 'Pending') {
            final price = offer.offeredPrice.toStringAsFixed(
              offer.offeredPrice % 1 == 0 ? 0 : 2,
            );
            _dispatchNotification(
              icon: Icons.local_offer_rounded,
              title: 'New Offer: RM$price',
              body:
                  '${offer.buyerName} offered RM$price for ${offer.listingTitle}.',
              actionLabel: 'Review',
              onAction: () => widget.onOpenOffersTab?.call(),
            );
          }
        }
      },
      onError: (_) {},
    );

    // 3. Real-time Outgoing Offers Listener (Buyer updates)
    _outgoingOfferSub = offerProvider.outgoingOffersStream(uid).listen(
      (offers) {
        if (!_outgoingSeeded) {
          for (final o in offers) {
            _knownOutgoingOfferStatus[o.id] = o.status;
          }
          _outgoingSeeded = true;
          return;
        }

        for (final offer in offers) {
          final prev = _knownOutgoingOfferStatus[offer.id];
          _knownOutgoingOfferStatus[offer.id] = offer.status;

          if (prev == null || prev == offer.status) continue;

          if (offer.status == 'Accepted') {
            _dispatchNotification(
              icon: Icons.verified_user_rounded,
              title: 'Offer Accepted!',
              body:
                  '${offer.sellerName} accepted your offer for ${offer.listingTitle}. Open My Hub for your 4-digit Meetup PIN.',
              actionLabel: 'View PIN',
              onAction: () => widget.onOpenOffersTab?.call(),
            );
          } else if (offer.status == 'Declined') {
            _dispatchNotification(
              icon: Icons.info_outline_rounded,
              title: 'Offer Declined',
              body:
                  '${offer.sellerName} declined your offer for ${offer.listingTitle}.',
              actionLabel: 'View',
              onAction: () => widget.onOpenOffersTab?.call(),
            );
          } else if (offer.status == 'Completed') {
            _dispatchNotification(
              icon: Icons.star_rounded,
              title: 'Trade Completed!',
              body:
                  'Handover verified for ${offer.listingTitle}. You can now rate ${offer.sellerName}.',
              actionLabel: 'Rate',
              onAction: () => widget.onOpenOffersTab?.call(),
            );
          }
        }
      },
      onError: (_) {},
    );
  }

  void _dispatchNotification({
    required IconData icon,
    required String title,
    required String body,
    required String actionLabel,
    VoidCallback? onAction,
  }) {
    if (!mounted) return;
    final enabled = context.read<ThemeProvider>().pushNotificationsEnabled;
    if (!enabled) return;

    HapticFeedback.mediumImpact();

    // 1. Native Android heads-up status bar notification
    NotificationService.instance.showSystemNotification(
      title: title,
      body: body,
    );

    // 2. Tappable floating in-app notification banner (Android + Web)
    _showFloatingBanner(
      icon: icon,
      title: title,
      body: body,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void _showFloatingBanner({
    required IconData icon,
    required String title,
    required String body,
    required String actionLabel,
    VoidCallback? onAction,
  }) {
    _dismissBanner();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    _bannerEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.paddingOf(ctx).top + 10,
        left: 16,
        right: 16,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.popColor(isDark).withValues(alpha: 0.65),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.popColor(isDark),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: AppColors.popForeground(isDark),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.lagoonWash,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onAction != null)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.popColor(isDark),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 36),
                        ),
                        onPressed: () {
                          _dismissBanner();
                          onAction();
                        },
                        child: Text(
                          actionLabel,
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.lagoonWash,
                      ),
                      onPressed: _dismissBanner,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_bannerEntry!);
    _bannerTimer = Timer(const Duration(seconds: 5), _dismissBanner);
  }

  void _dismissBanner() {
    _bannerTimer?.cancel();
    _bannerTimer = null;
    _bannerEntry?.remove();
    _bannerEntry = null;
  }

  void _cancelListeners() {
    _chatSub?.cancel();
    _incomingOfferSub?.cancel();
    _outgoingOfferSub?.cancel();
    _chatSub = null;
    _incomingOfferSub = null;
    _outgoingOfferSub = null;
    _chatsSeeded = false;
    _incomingSeeded = false;
    _outgoingSeeded = false;
    _knownChatTimes.clear();
    _knownIncomingOfferStatus.clear();
    _knownOutgoingOfferStatus.clear();
  }

  @override
  void dispose() {
    _dismissBanner();
    _cancelListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
