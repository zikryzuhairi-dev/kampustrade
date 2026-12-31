import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/boost_ad_sheet.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/make_offer_sheet.dart';
import '../../widgets/safety_widgets.dart';
import '../../widgets/stitch_app_bar_button.dart';

class ItemDetailScreen extends StatelessWidget {
  final ListingModel listing;

  const ItemDetailScreen({super.key, required this.listing});

  Future<void> _openChat(BuildContext context, ListingModel liveListing) async {
    final verified = await ensureEmailVerifiedOrPrompt(
      context,
      actionLabel: 'chat with a seller',
    );
    if (!verified || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    if (auth.isUserBlocked(liveListing.sellerId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You have blocked this seller. Unblock them in Settings first.',
          ),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    final buyerId = auth.currentUid;
    final rawName = auth.currentUser?.fullName.trim() ?? '';
    final buyerName = rawName.isNotEmpty ? rawName : 'Verified Student';
    if (buyerId == null) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final room = await context.read<ChatProvider>().getOrCreateChatRoom(
            listing: liveListing,
            buyerId: buyerId,
            buyerName: buyerName,
          );
      navigator.pushNamed(AppRoutes.chat, arguments: room);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not open chat: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

    return StreamBuilder<ListingModel?>(
      stream: context.read<ListingProvider>().listingStream(listing.id),
      initialData: listing,
      builder: (context, snapshot) {
        final liveListing = snapshot.data;
        if (liveListing == null) {
          return Scaffold(
            appBar: AppBar(
              leadingWidth: 64,
              leading: const StitchBackButton(),
              title: const Text('Item Details'),
            ),
            body: const Center(
              child: Text('This listing has been removed by the seller.'),
            ),
          );
        }

        final isOwner = auth.currentUid == liveListing.sellerId;
        final isSaved = auth.isListingSaved(liveListing.id);
        final isService = liveListing.type == ListingType.service;
        final dateStr = DateFormat('d MMM yyyy').format(liveListing.createdAt);
        final priceText =
            'RM${liveListing.price.toStringAsFixed(liveListing.price % 1 == 0 ? 0 : 2)}';

        Widget heroImage = AspectRatio(
          aspectRatio: 1.15,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'listing_img_${liveListing.id}',
                child: ListingImage(
                  imageUrl: liveListing.imageUrl,
                  category: liveListing.category,
                  type: liveListing.type,
                  borderRadius: 16,
                  iconSize: 64,
                ),
              ),
              if (liveListing.isActivelyFeatured)
                const Positioned(
                  top: 12,
                  right: 12,
                  child: SponsoredBadge(),
                ),
            ],
          ),
        );

        Widget actionButtons = isOwner
            ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.form,
                          arguments: liveListing,
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text(
                        'Edit Listing',
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: (!liveListing.isActivelyFeatured &&
                                liveListing.isAvailable)
                            ? AppColors.popShadow(isDark: isDark)
                            : const [],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: liveListing.isActivelyFeatured ||
                                !liveListing.isAvailable
                            ? null
                            : () => showBoostAdSheet(context, liveListing),
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        label: Text(
                          liveListing.isActivelyFeatured
                              ? 'Sponsored'
                              : 'Boost (RM5)',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openChat(context, liveListing),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        'Chat Seller',
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: liveListing.isAvailable
                            ? AppColors.popShadow(isDark: isDark)
                            : const [],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: liveListing.isAvailable
                            ? () async {
                                final verified =
                                    await ensureEmailVerifiedOrPrompt(
                                  context,
                                  actionLabel: 'make an offer',
                                );
                                if (!verified || !context.mounted) return;
                                showMakeOfferSheet(
                                  context: context,
                                  listing: liveListing,
                                );
                              }
                            : null,
                        icon: const Icon(
                          Icons.local_offer_outlined,
                          size: 18,
                        ),
                        label: Text(
                          liveListing.isAvailable
                              ? 'Make Offer'
                              : liveListing.status,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ],
              );

        Widget detailsColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Price + Type & Status Badges
            Row(
              children: [
                Text(
                  priceText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: AppColors.priceColor(isDark),
                    fontFeatures: AppColors.numericFeatures,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isService
                        ? AppColors.serviceTeal
                        : AppColors.lagoonTeal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    liveListing.type.displayLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(status: liveListing.status),
              ],
            ),
            const SizedBox(height: 10),

            // Title
            Text(liveListing.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),

            // Metadata Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    AppConstants.categoryIcon(liveListing.category),
                    size: 16,
                  ),
                  label: Text(liveListing.category),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  avatar: const Icon(Icons.verified_outlined, size: 16),
                  label: Text(liveListing.condition),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  label: Text(dateStr),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Meetup Safe-Zone Card
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.shield_outlined,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Meetup: ${liveListing.meetupZone}',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Campus Safe-Zone • COD or DuitNow QR on meetup',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Description
            Text('Description', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              liveListing.description,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
            const SizedBox(height: 18),

            // Live Seller Verification Card (matching Stitch bordered seller card)
            FutureBuilder<UserModel?>(
              future: context
                  .read<AuthProvider>()
                  .getUserById(liveListing.sellerId),
              builder: (context, sellerSnap) {
                final seller = sellerSnap.data;
                final sellerFullName = seller?.fullName.trim() ?? '';
                final fallbackName = liveListing.sellerName.trim();
                final sellerName = sellerFullName.isNotEmpty
                    ? sellerFullName
                    : (fallbackName.isNotEmpty
                        ? fallbackName
                        : 'Verified Student');

                return Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: sellerName,
                          photoData: seller?.photoBase64 ?? '',
                          radius: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sellerName,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 5),
                              TrustRatingRow(user: seller),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (isDesktop) ...[
              const SizedBox(height: 22),
              actionButtons,
            ],
          ],
        );

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 64,
            leading: const StitchBackButton(),
            title: const Text('Item Details'),
            actions: [
              if (!isOwner)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: StitchAppBarButton(
                    icon: Icons.flag_outlined,
                    tooltip: 'Report Suspicious Listing',
                    onPressed: () {
                      showReportScamSheet(
                        context: context,
                        targetType: 'listing',
                        targetId: liveListing.id,
                        targetUserId: liveListing.sellerId,
                        targetLabel: liveListing.title,
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StitchAppBarButton(
                  icon: isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  iconColor: isSaved ? AppColors.popColor(isDark) : null,
                  tooltip: isSaved ? 'Remove from Saved' : 'Save Item',
                  onPressed: () {
                    context
                        .read<AuthProvider>()
                        .toggleSavedListing(liveListing.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isSaved
                              ? 'Removed from Saved Items'
                              : 'Saved to your list',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 24 : 16,
              isDesktop ? 20 : 8,
              isDesktop ? 24 : 16,
              isDesktop ? 40 : 108,
            ),
            child: isDesktop
                ? Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1020),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: heroImage),
                          const SizedBox(width: 28),
                          Expanded(flex: 6, child: detailsColumn),
                        ],
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heroImage,
                      const SizedBox(height: 16),
                      detailsColumn,
                    ],
                  ),
          ),
          bottomNavigationBar: isDesktop
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: actionButtons,
                  ),
                ),
        );
      },
    );
  }
}
