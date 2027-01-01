import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/custom_app_bar_button.dart';

class SavedItemsScreen extends StatelessWidget {
  const SavedItemsScreen({super.key});

  int _columnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final savedIds = auth.currentUser?.savedListingIds ?? [];
    final myUid = auth.currentUid;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const StitchBackButton(),
        title: const Text('Saved Items'),
      ),
      body: savedIds.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 52,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No saved items yet',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the bookmark icon on any listing to save it here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: kDesktopMaxContentWidth,
                ),
                child: StreamBuilder<List<ListingModel>>(
                  stream: context.read<ListingProvider>().listingsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Loading saved items...'),
                          ],
                        ),
                      );
                    }

                    final savedListings = (snapshot.data ?? [])
                        .where((l) => savedIds.contains(l.id))
                        .toList();

                    if (savedListings.isEmpty) {
                      return const Center(
                        child: Text(
                          'Your saved listings are no longer available.',
                        ),
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = _columnsForWidth(constraints.maxWidth);
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: savedListings.length,
                          itemBuilder: (context, index) {
                            final item = savedListings[index];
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
                    );
                  },
                ),
              ),
            ),
    );
  }
}
