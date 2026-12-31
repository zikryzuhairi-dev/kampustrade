import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/center_action_nav_bar.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/listing_card.dart';

enum _ExploreTypeFilter { all, goods, services }

enum _PriceSort { newest, lowToHigh, highToLow }

class ExploreScreen extends StatefulWidget {
  final String externalSearchQuery;

  const ExploreScreen({super.key, this.externalSearchQuery = ''});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _ExploreTypeFilter _typeFilter = _ExploreTypeFilter.all;
  String _selectedCategory = 'All';
  _PriceSort _priceSort = _PriceSort.newest;

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalSearchQuery != oldWidget.externalSearchQuery &&
        widget.externalSearchQuery != _query) {
      _query = widget.externalSearchQuery;
      _searchController.text = widget.externalSearchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _currentCategories {
    switch (_typeFilter) {
      case _ExploreTypeFilter.all:
        return AppConstants.allFilterCategories;
      case _ExploreTypeFilter.goods:
        return ['All', ...AppConstants.goodsCategories];
      case _ExploreTypeFilter.services:
        return ['All', ...AppConstants.serviceCategories];
    }
  }

  List<ListingModel> _filterAndSort(List<ListingModel> listings) {
    final lowerQuery = _query.trim().toLowerCase();

    final filtered = listings.where((item) {
      if (_typeFilter == _ExploreTypeFilter.goods &&
          item.type != ListingType.goods) {
        return false;
      }
      if (_typeFilter == _ExploreTypeFilter.services &&
          item.type != ListingType.service) {
        return false;
      }
      if (_selectedCategory != 'All' &&
          item.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (lowerQuery.isNotEmpty) {
        final matchTitle = item.title.toLowerCase().contains(lowerQuery);
        final matchDesc = item.description.toLowerCase().contains(lowerQuery);
        final matchCat = item.category.toLowerCase().contains(lowerQuery);
        final matchZone = item.meetupZone.toLowerCase().contains(lowerQuery);
        final matchSeller = item.sellerName.toLowerCase().contains(lowerQuery);
        return matchTitle ||
            matchDesc ||
            matchCat ||
            matchZone ||
            matchSeller;
      }
      return true;
    }).toList();

    switch (_priceSort) {
      case _PriceSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _PriceSort.lowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case _PriceSort.highToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    return filtered;
  }

  int _gridColumnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final myUid = context.watch<AuthProvider>().currentUid;
    final listingProvider = context.read<ListingProvider>();
    final theme = Theme.of(context);
    final categories = _currentCategories;
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    final bottomPadding =
        isDesktop ? 32.0 : CenterActionNavBar.reservedScrollPadding;
    final hPad = isDesktop ? 24.0 : 16.0;

    final sortButton = PopupMenuButton<_PriceSort>(
      icon: const Icon(Icons.sort_rounded),
      tooltip: 'Sort listings',
      initialValue: _priceSort,
      onSelected: (value) => setState(() => _priceSort = value),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _PriceSort.newest,
          child: Text('Newest First'),
        ),
        PopupMenuItem(
          value: _PriceSort.lowToHigh,
          child: Text('Price: Low to High'),
        ),
        PopupMenuItem(
          value: _PriceSort.highToLow,
          child: Text('Price: High to Low'),
        ),
      ],
    );

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final columns = _gridColumnsForWidth(constraints.maxWidth);
        return Column(
          children: [
            // Search Bar (Mobile or secondary refinement on Desktop)
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isDesktop ? 20 : 10,
                hPad,
                10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _query = val),
                      decoration: InputDecoration(
                        hintText: 'Search goods, services, or meetup zones...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  if (isDesktop) ...[
                    const SizedBox(width: 12),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: sortButton,
                    ),
                  ],
                ],
              ),
            ),

            // All | Goods | Services Segmented Toggle
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<_ExploreTypeFilter>(
                  segments: const [
                    ButtonSegment(
                      value: _ExploreTypeFilter.all,
                      label: Text('All', maxLines: 1, softWrap: false),
                    ),
                    ButtonSegment(
                      value: _ExploreTypeFilter.goods,
                      label: Text('Goods', maxLines: 1, softWrap: false),
                      icon: Icon(Icons.inventory_2_outlined, size: 16),
                    ),
                    ButtonSegment(
                      value: _ExploreTypeFilter.services,
                      label: Text('Services', maxLines: 1, softWrap: false),
                      icon: Icon(Icons.handyman_outlined, size: 16),
                    ),
                  ],
                  selected: {_typeFilter},
                  onSelectionChanged: (set) {
                    setState(() {
                      _typeFilter = set.first;
                      _selectedCategory = 'All';
                    });
                  },
                ),
              ),
            ),

            // Category Chips
            SizedBox(
              height: 54,
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 4),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),

            // Dynamic Results Grid
            Expanded(
              child: StreamBuilder<List<ListingModel>>(
                stream: listingProvider.listingsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Searching marketplace...'),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Could not load search results.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final auth = context.watch<AuthProvider>();
                  final visible = (snapshot.data ?? []).where((l) {
                    if (auth.isUserBlocked(l.sellerId)) return false;
                    if (l.isAutoHidden && l.sellerId != myUid) return false;
                    return true;
                  }).toList();
                  final results = _filterAndSort(visible);

                  if (results.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          12,
                          24,
                          bottomPadding,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 52,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No matching listings found',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try another keyword or reset your filters.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                            if (_query.isNotEmpty ||
                                _selectedCategory != 'All' ||
                                _typeFilter != _ExploreTypeFilter.all) ...[
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _typeFilter = _ExploreTypeFilter.all;
                                    _selectedCategory = 'All';
                                  });
                                },
                                child: const Text(
                                  'Reset Filters',
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      10,
                      hPad,
                      bottomPadding,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: isDesktop ? 16 : 12,
                      mainAxisSpacing: isDesktop ? 16 : 12,
                      childAspectRatio: isDesktop ? 0.82 : 0.76,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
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
                  );
                },
              ),
            ),
          ],
        );
      },
    );

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Explore & Search'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: sortButton,
                ),
              ],
            ),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: kDesktopMaxContentWidth,
                ),
                child: content,
              ),
            )
          : content,
    );
  }
}
