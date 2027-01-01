import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/center_action_nav_bar.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/kampustrade_logo.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/safety_widgets.dart';
import '../../widgets/custom_app_bar_button.dart';

enum _HomeTypeFilter { all, goods, services }

enum _HomeSort { newest, lowToHigh, highToLow }

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final String externalSearchQuery;

  const HomeScreen({
    super.key,
    required this.onOpenDrawer,
    this.externalSearchQuery = '',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All';
  _HomeTypeFilter _desktopTypeFilter = _HomeTypeFilter.all;
  _HomeSort _desktopSort = _HomeSort.newest;
  bool _hideSold = true;

  static const List<String> _mobileFilters = [
    'All',
    'Electronics',
    'Books',
    'Services',
    'Room Essentials',
    'Tutoring',
  ];

  static const List<String> _desktopCategories = [
    'All',
    'Electronics',
    'Books',
    'Room Essentials',
    'Tutoring',
    'Design & Printing',
  ];

  List<ListingModel> _applyFilter(List<ListingModel> all, bool isDesktop) {
    final query = widget.externalSearchQuery.trim().toLowerCase();
    var list = _hideSold ? all.where((l) => l.status != 'Sold').toList() : [...all];

    if (query.isNotEmpty) {
      list = list.where((l) {
        return l.title.toLowerCase().contains(query) ||
            l.description.toLowerCase().contains(query) ||
            l.category.toLowerCase().contains(query) ||
            l.meetupZone.toLowerCase().contains(query) ||
            l.sellerName.toLowerCase().contains(query);
      }).toList();
    }

    if (isDesktop) {
      if (_desktopTypeFilter == _HomeTypeFilter.goods) {
        list = list.where((l) => l.type == ListingType.goods).toList();
      } else if (_desktopTypeFilter == _HomeTypeFilter.services) {
        list = list.where((l) => l.type == ListingType.service).toList();
      }
      if (_selectedFilter != 'All' && _selectedFilter != 'Services') {
        list = list
            .where((l) =>
                l.category.toLowerCase() == _selectedFilter.toLowerCase())
            .toList();
      }
      switch (_desktopSort) {
        case _HomeSort.newest:
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        case _HomeSort.lowToHigh:
          list.sort((a, b) => a.price.compareTo(b.price));
        case _HomeSort.highToLow:
          list.sort((a, b) => b.price.compareTo(a.price));
      }
    } else {
      if (_selectedFilter == 'Services') {
        list = list.where((l) => l.type == ListingType.service).toList();
      } else if (_selectedFilter != 'All') {
        list = list
            .where((l) =>
                l.category.toLowerCase() == _selectedFilter.toLowerCase())
            .toList();
      }
    }

    return list;
  }

  int _gridColumnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  String _sortLabel(_HomeSort sort) {
    switch (sort) {
      case _HomeSort.newest:
        return 'Newest';
      case _HomeSort.lowToHigh:
        return 'Price: Low';
      case _HomeSort.highToLow:
        return 'Price: High';
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = context.watch<AuthProvider>().currentUid;
    final listingProvider = context.read<ListingProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    final bottomPadding =
        isDesktop ? 40.0 : CenterActionNavBar.reservedScrollPadding;

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              leadingWidth: 64,
              leading: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: StitchAppBarButton(
                  icon: Icons.menu_rounded,
                  tooltip: 'Open Menu',
                  onPressed: widget.onOpenDrawer,
                ),
              ),
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KampusTradeLogo(
                    size: 32,
                    borderRadius: 9,
                    showBorder: true,
                  ),
                  SizedBox(width: 8),
                  Text(AppConstants.appName),
                ],
              ),
              actions: [
                StreamBuilder<int>(
                  stream: myUid == null
                      ? Stream.value(0)
                      : context
                          .read<ChatProvider>()
                          .unreadChatsCountStream(myUid),
                  builder: (context, snap) {
                    final unread = snap.data ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: StitchAppBarButton(
                        icon: Icons.chat_bubble_outline_rounded,
                        tooltip: 'Active Chats',
                        badgeCount: unread,
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.activeChats);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _gridColumnsForWidth(constraints.maxWidth);
          final hPad = isDesktop ? 24.0 : 16.0;

          return StreamBuilder<List<ListingModel>>(
            stream: listingProvider.listingsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading campus marketplace...'),
                    ],
                  ),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 48,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Unable to load listings',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Check your internet connection and reopen the tab.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final auth = context.watch<AuthProvider>();
              final allListings = (snapshot.data ?? []).where((l) {
                if (auth.isUserBlocked(l.sellerId)) return false;
                if (l.isAutoHidden && l.sellerId != myUid) return false;
                return true;
              }).toList();
              final featuredListings = allListings
                  .where((l) => l.isActivelyFeatured && l.isAvailable)
                  .toList();
              final filteredListings = _applyFilter(allListings, isDesktop);

              // AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
              Widget scrollBody = CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(
                    child: EmailVerificationBanner(),
                  ),
                  // Featured on Campus Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        isDesktop ? 22 : 10,
                        hPad,
                        10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Featured on Campus',
                            style: isDesktop
                                ? theme.textTheme.titleLarge
                                : theme.textTheme.titleMedium,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceSubtle
                                  : AppColors.lagoonWash,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'RM5 / 7d Ads',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.darkBrandTint
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppColors.numericFeatures,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Featured Strip (Desktop 3-col Grid vs Mobile Carousel)
                  if (featuredListings.isNotEmpty)
                    if (isDesktop)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.48,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = featuredListings[index];
                              return FeaturedListingCard(
                                listing: item,
                                expandWidth: true,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.detail,
                                    arguments: item,
                                  );
                                },
                              );
                            },
                            childCount: featuredListings.length > 3
                                ? 3
                                : featuredListings.length,
                          ),
                        ),
                      )
                    else
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 174,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            scrollDirection: Axis.horizontal,
                            itemCount: featuredListings.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final item = featuredListings[index];
                              return FeaturedListingCard(
                                listing: item,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.detail,
                                    arguments: item,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      )
                  else
                    SliverToBoxAdapter(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: hPad),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.popMarigoldDark
                                        .withValues(alpha: 0.22)
                                    : AppColors.popMarigoldSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.bolt_rounded,
                                size: 20,
                                color: isDark
                                    ? AppColors.popMarigoldDark
                                    : AppColors.popMarigoldShadow,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Boost any listing from My Hub to pin it here for RM5 / 7 days.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Desktop Filter Toolbar vs Mobile Filter Chips
                  if (isDesktop)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 8),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _DesktopTypeSegment(
                                  selected: _desktopTypeFilter,
                                  onChanged: (next) => setState(
                                    () => _desktopTypeFilter = next,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                for (final chip in _desktopCategories)
                                  ChoiceChip(
                                    label: Text(chip),
                                    selected: _selectedFilter == chip,
                                    onSelected: (_) {
                                      setState(() => _selectedFilter = chip);
                                    },
                                  ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _ActiveOnlyPill(
                                  hideSold: _hideSold,
                                  onTap: () =>
                                      setState(() => _hideSold = !_hideSold),
                                ),
                                const SizedBox(width: 10),
                                PopupMenuButton<_HomeSort>(
                                  tooltip: 'Sort listings',
                                  initialValue: _desktopSort,
                                  onSelected: (v) =>
                                      setState(() => _desktopSort = v),
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: _HomeSort.newest,
                                      child: Text('Newest First'),
                                    ),
                                    PopupMenuItem(
                                      value: _HomeSort.lowToHigh,
                                      child: Text('Price: Low to High'),
                                    ),
                                    PopupMenuItem(
                                      value: _HomeSort.highToLow,
                                      child: Text('Price: High to Low'),
                                    ),
                                  ],
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: theme.colorScheme.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _sortLabel(_desktopSort),
                                          style: theme.textTheme.labelMedium,
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 58,
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 4),
                          scrollDirection: Axis.horizontal,
                          itemCount: _mobileFilters.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final chip = _mobileFilters[index];
                            final selected = _selectedFilter == chip;
                            return ChoiceChip(
                              label: Text(chip),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _selectedFilter = chip);
                              },
                            );
                          },
                        ),
                      ),
                    ),

                  // Section Title + Active Only toggle (Mobile) / Count (Desktop)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        isDesktop ? 12 : 10,
                        hPad,
                        12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Campus Marketplace (${filteredListings.length})',
                              style: (isDesktop
                                      ? theme.textTheme.titleLarge
                                      : theme.textTheme.titleMedium)
                                  ?.copyWith(
                                fontFeatures: AppColors.numericFeatures,
                              ),
                            ),
                          ),
                          if (!isDesktop)
                            _ActiveOnlyPill(
                              hideSold: _hideSold,
                              onTap: () =>
                                  setState(() => _hideSold = !_hideSold),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Empty State or Responsive GridView
                  if (filteredListings.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            28,
                            24,
                            28,
                            bottomPadding,
                          ),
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
                                  Icons.storefront_outlined,
                                  size: 44,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                allListings.isEmpty
                                    ? 'No campus listings yet'
                                    : 'No matching listings found',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                allListings.isEmpty
                                    ? (isDesktop
                                        ? 'Click "+ Sell Item" in the top bar to post the first campus listing or service.'
                                        : 'Tap the sunlit + button below to post the first item or student service.')
                                    : 'Switch filters or show sold items to see more campus listings.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                              if (allListings.isEmpty) ...[
                                const SizedBox(height: 18),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.form,
                                    );
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text(
                                    'Post a Listing',
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        0,
                        hPad,
                        isDesktop ? 28 : bottomPadding,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: isDesktop ? 16 : 12,
                          mainAxisSpacing: isDesktop ? 16 : 12,
                          childAspectRatio: isDesktop ? 0.82 : 0.76,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = filteredListings[index];
                            return ListingGridCard(
                              listing: item,
                              isMine: myUid != null && item.sellerId == myUid,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.detail,
                                  arguments: item,
                                );
                              },
                            );
                          },
                          childCount: filteredListings.length,
                        ),
                      ),
                    ),

                  // Desktop Web Footer matching Stitch DesktopHome.html
                  if (isDesktop)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: Column(
                          children: [
                            const Divider(),
                            const SizedBox(height: 16),
                            Text(
                              '${AppConstants.appName} • ${AppConstants.communityTagline} • Trade Safe',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontFeatures: AppColors.numericFeatures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );

              if (isDesktop) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kDesktopMaxContentWidth,
                    ),
                    child: scrollBody,
                  ),
                );
              }
              return scrollBody;
            },
          );
        },
      ),
    );
  }
}

class _ActiveOnlyPill extends StatelessWidget {
  final bool hideSold;
  final VoidCallback onTap;

  const _ActiveOnlyPill({
    required this.hideSold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = AppColors.priceColor(isDark);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hideSold
                    ? Icons.check_circle_outline_rounded
                    : Icons.visibility_outlined,
                size: 15,
                color: hideSold ? activeColor : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                hideSold ? 'Active Only' : 'Showing Sold',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: hideSold
                      ? activeColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTypeSegment extends StatelessWidget {
  final _HomeTypeFilter selected;
  final ValueChanged<_HomeTypeFilter> onChanged;

  const _DesktopTypeSegment({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final containerBg =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle;

    Widget tab(_HomeTypeFilter value, String label) {
      final isSelected = selected == value;
      return Material(
        color: isSelected
            ? (isDark ? AppColors.darkBrandTint : AppColors.lagoonTeal)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? (isDark ? AppColors.darkBg : Colors.white)
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tab(_HomeTypeFilter.all, 'All'),
          tab(_HomeTypeFilter.goods, 'Goods'),
          tab(_HomeTypeFilter.services, 'Services'),
        ],
      ),
    );
  }
}
