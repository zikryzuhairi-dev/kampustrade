import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/image_helper.dart';
import '../models/listing_model.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String photoData;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoData = '',
    this.radius = 22,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'K';
    final bg = backgroundColor ??
        (isDark ? AppColors.darkSurfaceSubtle : AppColors.lagoonWash);
    final fg = foregroundColor ?? AppColors.priceColor(isDark);

    if (ImageHelper.isDataUri(photoData)) {
      final bytes = ImageHelper.decodeDataUri(photoData);
      if (bytes != null) {
        return CircleAvatar(
          radius: radius,
          backgroundColor: bg,
          backgroundImage: MemoryImage(bytes),
        );
      }
    } else if (ImageHelper.isNetworkUrl(photoData)) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        backgroundImage: NetworkImage(photoData),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.78,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class ListingImage extends StatelessWidget {
  final String imageUrl;
  final String category;
  final ListingType type;
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;

  const ListingImage({
    super.key,
    required this.imageUrl,
    required this.category,
    required this.type,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle;
    final iconColor = isDark
        ? AppColors.darkBrandTint
        : AppColors.lagoonTeal.withValues(alpha: 0.75);

    Widget placeholder() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: Icon(
            AppConstants.categoryIcon(category),
            size: iconSize,
            color: iconColor,
          ),
        ),
      );
    }

    final trimmed = imageUrl.trim();
    if (ImageHelper.isDataUri(trimmed)) {
      final bytes = ImageHelper.decodeDataUri(trimmed);
      if (bytes == null) return placeholder();
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.memory(
          bytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => placeholder(),
        ),
      );
    }

    if (!ImageHelper.isNetworkUrl(trimmed)) {
      return placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        trimmed,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return placeholder();
        },
      ),
    );
  }
}

/// Reusable semantic status pill (always icon + word, never color alone).
class StatusPill extends StatelessWidget {
  final String status;

  const StatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color color;
    switch (status) {
      case 'Available':
      case 'Accepted':
      case 'Completed':
        icon = Icons.check_circle_outline_rounded;
        color = AppColors.successGreen;
      case 'Reserved':
      case 'Pending':
        icon = Icons.schedule_rounded;
        color = AppColors.warningAmber;
      default:
        icon = Icons.cancel_outlined;
        color = AppColors.dangerRed;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            status,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sunlit Marigold "Sponsored" badge with Deep Lagoon Ink icon & label.
class SponsoredBadge extends StatelessWidget {
  const SponsoredBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = AppColors.popForeground(isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.popColor(isDark),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 12, color: fg),
          const SizedBox(width: 2),
          Text(
            'Sponsored',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class ListingGridCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;
  final bool isMine;

  const ListingGridCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.isMine = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isService = listing.type == ListingType.service;
    final isSold = listing.status == 'Sold';
    final isReserved = listing.status == 'Reserved';
    final priceText =
        'RM${listing.price.toStringAsFixed(listing.price % 1 == 0 ? 0 : 2)}';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'listing_img_${listing.id}',
                    child: ListingImage(
                      imageUrl: listing.imageUrl,
                      category: listing.category,
                      type: listing.type,
                      borderRadius: 0,
                      iconSize: 38,
                    ),
                  ),
                  if (listing.isActivelyFeatured || isMine)
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.45, 0.78, 1.0],
                            colors: [
                              Colors.black.withValues(alpha: 0.14),
                              Colors.transparent,
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.28),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isService
                            ? AppColors.serviceTeal
                            : AppColors.lagoonTeal,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        listing.type.displayLabel,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (isMine)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Text(
                          'Yours',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (listing.isActivelyFeatured)
                    const Positioned(
                      bottom: 8,
                      right: 8,
                      child: SponsoredBadge(),
                    ),
                  if (isSold || isReserved)
                    Container(
                      color: AppColors.darkBg.withValues(alpha: 0.56),
                      alignment: Alignment.center,
                      child: StatusPill(status: listing.status),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    priceText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.priceColor(isDark),
                      fontFeatures: AppColors.numericFeatures,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          listing.meetupZone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FeaturedListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;
  final bool expandWidth;

  const FeaturedListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.expandWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priceText =
        'RM${listing.price.toStringAsFixed(listing.price % 1 == 0 ? 0 : 2)}';

    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ListingImage(
                    imageUrl: listing.imageUrl,
                    category: listing.category,
                    type: listing.type,
                    borderRadius: 0,
                    iconSize: 34,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.5, 0.8, 1.0],
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.14),
                            Colors.black.withValues(alpha: 0.36),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 8,
                    right: 8,
                    child: SponsoredBadge(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        priceText,
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.priceColor(isDark),
                          fontFeatures: AppColors.numericFeatures,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          listing.meetupZone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (expandWidth) return card;
    return SizedBox(width: 248, child: card);
  }
}
