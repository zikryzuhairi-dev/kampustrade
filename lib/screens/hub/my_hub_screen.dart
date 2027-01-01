import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing_model.dart';
import '../../models/offer_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/offer_provider.dart';
import '../../widgets/boost_ad_sheet.dart';
import '../../widgets/center_action_nav_bar.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/safety_widgets.dart';

class MyHubScreen extends StatefulWidget {
  const MyHubScreen({super.key});

  @override
  State<MyHubScreen> createState() => _MyHubScreenState();
}

class _MyHubScreenState extends State<MyHubScreen> {
  int _selectedTab = 0; // 0 = My Listings, 1 = Offers
  bool _showIncomingOffers = true;

  Future<void> _confirmDelete(ListingModel listing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: Text(
          'Are you sure you want to permanently remove "${listing.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Delete', maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      await context.read<ListingProvider>().deleteListing(listing.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing deleted.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete listing: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _changeStatus(ListingModel listing, String nextStatus) async {
    if (listing.status == nextStatus) return;
    try {
      await context.read<ListingProvider>().updateListingStatus(
            listing: listing,
            newStatus: nextStatus,
            recordSdg8Sale: nextStatus == 'Sold',
          );
      if (!mounted) return;
      final message = nextStatus == 'Sold'
          ? 'Marked as Sold. RM${listing.price.toStringAsFixed(0)} added to your Campus Impact.'
          : 'Listing status updated to $nextStatus.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: nextStatus == 'Sold'
              ? AppColors.successGreen
              : (nextStatus == 'Reserved'
                  ? AppColors.warningAmber
                  : AppColors.lagoonTeal),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _respondOffer(OfferModel offer, String status) async {
    try {
      await context.read<OfferProvider>().respondToOffer(
            offer: offer,
            newStatus: status,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'Accepted'
                ? 'Offer accepted! Listing reserved. Ask the buyer for their 4-digit PIN at the campus meetup to complete.'
                : 'Offer declined.',
          ),
          backgroundColor: status == 'Accepted'
              ? AppColors.successGreen
              : AppColors.textPrimary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update offer: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _withdrawOffer(OfferModel offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Withdraw Offer?'),
        content: Text(
          'Cancel your RM${offer.offeredPrice.toStringAsFixed(2)} offer on "${offer.listingTitle}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Withdraw', maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<OfferProvider>().withdrawOffer(offer.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offer withdrawn.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to withdraw offer: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUid;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

    final bodyContent = uid == null
        ? const Center(child: Text('Please log in to view My Hub.'))
        : Column(
            children: [
              // Stitch-style segmented pill tabs inside #E6F3F4 container
              StreamBuilder<int>(
                stream: context
                    .read<OfferProvider>()
                    .pendingIncomingCountStream(uid),
                builder: (context, pendingSnap) {
                  final pendingCount = pendingSnap.data ?? 0;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      isDesktop ? 22 : 10,
                      16,
                      14,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceSubtle
                            : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _HubSegmentTab(
                              label: 'My Listings',
                              icon: Icons.inventory_2_outlined,
                              selected: _selectedTab == 0,
                              onTap: () => setState(() => _selectedTab = 0),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _HubSegmentTab(
                              label: 'Offers',
                              icon: Icons.local_offer_outlined,
                              selected: _selectedTab == 1,
                              badgeCount: pendingCount,
                              onTap: () => setState(() => _selectedTab = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: _selectedTab == 0
                    ? _buildMyListingsTab(uid, isDesktop)
                    : _buildOffersTab(uid, isDesktop),
              ),
            ],
          );

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('My Hub'),
            ),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: bodyContent,
              ),
            )
          : bodyContent,
    );
  }

  Widget _buildMyListingsTab(String uid, bool isDesktop) {
    final listingProvider = context.read<ListingProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomPad =
        isDesktop ? 32.0 : CenterActionNavBar.reservedScrollPadding;

    return StreamBuilder<List<ListingModel>>(
      stream: listingProvider.myListingsStream(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Loading your listings...'),
              ],
            ),
          );
        }

        final myItems = snapshot.data ?? [];
        if (myItems.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(28, 16, 28, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.sell_outlined,
                      size: 42,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'You have no listings yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isDesktop
                        ? 'Click "+ Sell Item" in the top bar to post goods or student services.'
                        : 'Tap the sunlit + button below to post goods or student services.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.form),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Post a Listing',
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPad),
          itemCount: myItems.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = myItems[index];
            final priceText =
                'RM${item.price.toStringAsFixed(item.price % 1 == 0 ? 0 : 2)}';
            final remainingDays = item.featuredUntil != null
                ? item.featuredUntil!.difference(DateTime.now()).inDays + 1
                : 0;
            final destructive = AppColors.destructiveColor(isDark);

            return Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.detail,
                    arguments: item,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListingImage(
                            imageUrl: item.imageUrl,
                            category: item.category,
                            type: item.type,
                            width: 80,
                            height: 80,
                            borderRadius: 12,
                            iconSize: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    if (item.isActivelyFeatured) ...[
                                      const SizedBox(width: 6),
                                      const SponsoredBadge(),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      priceText,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        color: AppColors.priceColor(isDark),
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: AppColors.numericFeatures,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusPill(status: item.status),
                                  ],
                                ),
                                if (item.isActivelyFeatured &&
                                    remainingDays > 0) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Featured on Home • $remainingDays day${remainingDays == 1 ? '' : 's'} remaining',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.priceColor(isDark),
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: AppColors.numericFeatures,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    SizedBox(
                                      height: 36,
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(56, 36),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          textStyle: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.form,
                                            arguments: item,
                                          );
                                        },
                                        child: const Text(
                                          'Edit',
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'Change Status',
                                      initialValue: item.status,
                                      onSelected: (next) =>
                                          _changeStatus(item, next),
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'Available',
                                          child: Text('Available'),
                                        ),
                                        PopupMenuItem(
                                          value: 'Reserved',
                                          child: Text('Reserved'),
                                        ),
                                        PopupMenuItem(
                                          value: 'Sold',
                                          child: Text('Sold'),
                                        ),
                                      ],
                                      child: Container(
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: theme.colorScheme.primary,
                                            width: 1.3,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Status',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.priceColor(isDark),
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_drop_down_rounded,
                                              size: 18,
                                              color:
                                                  AppColors.priceColor(isDark),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 36,
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(64, 36),
                                          foregroundColor: destructive,
                                          side: BorderSide(
                                            color: destructive,
                                            width: 1.3,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          textStyle: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        onPressed: () => _confirmDelete(item),
                                        child: const Text(
                                          'Delete',
                                          maxLines: 1,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (item.isAvailable && !item.isActivelyFeatured) ...[
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: AppColors.popShadow(isDark: isDark),
                          ),
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => showBoostAdSheet(context, item),
                            icon: const Icon(Icons.bolt_rounded, size: 18),
                            label: const Text(
                              'Boost Ad (RM5/7d)',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // AI-assisted: Google Antigravity, see AI Log #4 & #6
  Widget _buildOffersTab(String uid, bool isDesktop) {
    final offerProvider = context.read<OfferProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final destructive = AppColors.destructiveColor(isDark);
    final bottomPad =
        isDesktop ? 32.0 : CenterActionNavBar.reservedScrollPadding;
    final stream = _showIncomingOffers
        ? offerProvider.incomingOffersStream(uid)
        : offerProvider.outgoingOffersStream(uid);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Incoming (Seller)'),
                selected: _showIncomingOffers,
                onSelected: (_) => setState(() => _showIncomingOffers = true),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Outgoing (Buyer)'),
                selected: !_showIncomingOffers,
                onSelected: (_) => setState(() => _showIncomingOffers = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<OfferModel>>(
            stream: stream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading offers...'),
                    ],
                  ),
                );
              }
              final offers = snapshot.data ?? [];
              if (offers.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 12, 24, bottomPad),
                    child: Text(
                      _showIncomingOffers
                          ? 'No incoming offers from buyers yet.'
                          : 'You have not submitted any offers yet.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPad),
                itemCount: offers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final offer = offers[index];
                  final isPending = offer.status == 'Pending';
                  final isAccepted = offer.status == 'Accepted';
                  final isCompleted = offer.status == 'Completed';
                  final timeStr =
                      DateFormat('d MMM, h:mm a').format(offer.createdAt);

                  return Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  offer.listingTitle,
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusPill(status: offer.status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Offer: RM${offer.offeredPrice.toStringAsFixed(2)}  •  Listed: RM${offer.listingPrice.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.priceColor(isDark),
                              fontFeatures: AppColors.numericFeatures,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _showIncomingOffers
                                ? 'From: ${offer.buyerName} • $timeStr'
                                : 'To: ${offer.sellerName} • $timeStr',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (offer.note.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              '"${offer.note}"',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                          if (_showIncomingOffers && isPending) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: destructive,
                                      side: BorderSide(
                                        color: destructive,
                                        width: 1.3,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                    ),
                                    onPressed: () =>
                                        _respondOffer(offer, 'Declined'),
                                    child: const Text(
                                      'Decline',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.successGreen,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                    ),
                                    onPressed: () =>
                                        _respondOffer(offer, 'Accepted'),
                                    child: const Text(
                                      'Accept Offer',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          // Seller: awaiting buyer's 4-digit Safe-Zone Meetup PIN
                          if (_showIncomingOffers && isAccepted) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceSubtle
                                    : AppColors.lagoonWash,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.shield_outlined,
                                    size: 18,
                                    color: AppColors.priceColor(isDark),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Meet at Campus Safe-Zone and enter ${offer.buyerName}\'s 4-digit PIN to finalize.',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    showConfirmHandoverDialog(context, offer),
                                icon: const Icon(Icons.pin_outlined, size: 18),
                                label: const Text(
                                  'Confirm Handover (4-Digit PIN)',
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ),
                          ],
                          // Buyer: secret 4-digit Meetup PIN card
                          if (!_showIncomingOffers &&
                              isAccepted &&
                              offer.handoverCode.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceSubtle
                                    : AppColors.lagoonWash,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.lagoonTeal
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.verified_user_outlined,
                                        size: 16,
                                        color: AppColors.priceColor(isDark),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Your Safe-Zone Handover PIN',
                                        style:
                                            theme.textTheme.labelMedium?.copyWith(
                                          color: AppColors.priceColor(isDark),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.popColor(isDark),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          offer.handoverCode.split('').join(' '),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.5,
                                            color:
                                                AppColors.popForeground(isDark),
                                            fontFeatures:
                                                AppColors.numericFeatures,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Share this code ONLY in person at the campus safe-zone after inspecting the item.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          // Mutual 1-5 Star Verified Trade Rating
                          if (isCompleted) ...[
                            const SizedBox(height: 10),
                            if (_showIncomingOffers && !offer.sellerRated)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () => showRateTradeSheet(
                                    context: context,
                                    offer: offer,
                                    peerName: offer.buyerName,
                                    peerRoleLabel: 'Buyer',
                                  ),
                                  icon: const Icon(Icons.star_outline_rounded,
                                      size: 18),
                                  label: const Text(
                                    'Rate Buyer (1-5 Stars)',
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                              )
                            else if (!_showIncomingOffers && !offer.buyerRated)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () => showRateTradeSheet(
                                    context: context,
                                    offer: offer,
                                    peerName: offer.sellerName,
                                    peerRoleLabel: 'Seller',
                                  ),
                                  icon: const Icon(Icons.star_outline_rounded,
                                      size: 18),
                                  label: const Text(
                                    'Rate Seller (1-5 Stars)',
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                              )
                            else
                              Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 15,
                                    color: AppColors.successGreen,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Verified rating submitted',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.successGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                          if (!_showIncomingOffers && isPending) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: destructive,
                                ),
                                onPressed: () => _withdrawOffer(offer),
                                icon: const Icon(Icons.close_rounded, size: 16),
                                label: const Text(
                                  'Withdraw Offer',
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HubSegmentTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _HubSegmentTab({
    required this.label,
    required this.icon,
    required this.selected,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeBg = isDark ? AppColors.darkBrandTint : AppColors.lagoonTeal;
    final activeFg = isDark ? AppColors.darkBg : Colors.white;
    final inactiveFg = theme.colorScheme.onSurfaceVariant;

    return Material(
      color: selected ? activeBg : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? activeFg : inactiveFg),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? activeFg : inactiveFg,
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: AppColors.popColor(isDark),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$badgeCount',
                    style: TextStyle(
                      color: AppColors.popForeground(isDark),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFeatures: AppColors.numericFeatures,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
