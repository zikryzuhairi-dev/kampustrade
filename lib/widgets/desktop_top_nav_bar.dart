import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'kampustrade_logo.dart';
import 'listing_card.dart';

/// Responsive breakpoint matching Stitch DesktopHome.html.
const double kDesktopBreakpoint = 900.0;
const double kDesktopMaxContentWidth = 1280.0;

/// Sticky 72px Desktop Web Top Navigation Bar matching Stitch DesktopHome.html.
// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class DesktopTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onSellTap;
  final VoidCallback onChatsTap;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onSearchCleared;
  final int unreadChatsCount;
  final int pendingOffersCount;
  final String userName;
  final String userPhotoData;

  const DesktopTopNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onSellTap,
    required this.onChatsTap,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onSearchCleared,
    this.unreadChatsCount = 0,
    this.pendingOffersCount = 0,
    required this.userName,
    this.userPhotoData = '',
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.surfaceWhite;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final inputFill =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle;

    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kDesktopMaxContentWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Brand Logo + Wordmark
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onTabSelected(0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const KampusTradeLogo(
                          size: 38,
                          borderRadius: 11,
                          showBorder: true,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppConstants.appName,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),

                // Pill Search Bar
                Expanded(
                  flex: 4,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: SizedBox(
                      height: 44,
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: searchController,
                        builder: (context, value, _) {
                          return TextField(
                            controller: searchController,
                            onChanged: onSearchChanged,
                            onSubmitted: onSearchSubmitted,
                            textInputAction: TextInputAction.search,
                            style: theme.textTheme.bodyMedium,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: inputFill,
                              hintText:
                                  'Search campus goods, services, or safe-zones...',
                              hintStyle: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 13.5,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              suffixIcon: value.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: onSearchCleared,
                                    )
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 0,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide(
                                  color: theme.colorScheme.primary,
                                  width: 1.8,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Horizontal Nav Links
                _DesktopNavLink(
                  label: 'Home',
                  isSelected: selectedIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
                const SizedBox(width: 4),
                _DesktopNavLink(
                  label: 'Explore',
                  isSelected: selectedIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
                const SizedBox(width: 4),
                _DesktopNavLink(
                  label: 'My Hub',
                  isSelected: selectedIndex == 2,
                  badgeCount: pendingOffersCount,
                  onTap: () => onTabSelected(2),
                ),
                const SizedBox(width: 4),
                _DesktopNavLink(
                  label: 'Chats',
                  isSelected: false,
                  badgeCount: unreadChatsCount,
                  onTap: onChatsTap,
                ),
                const SizedBox(width: 16),

                // 10% Loud Pop Sunlit Marigold "+ Sell Item" CTA
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppColors.popShadow(isDark: isDark),
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.popColor(isDark),
                      foregroundColor: AppColors.popForeground(isDark),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onSellTap,
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text(
                      'Sell Item',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Clickable Circular Profile Avatar
                Tooltip(
                  message: 'Profile & Campus Impact',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onTabSelected(3),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedIndex == 3
                              ? theme.colorScheme.primary
                              : borderColor,
                          width: selectedIndex == 3 ? 2 : 1.2,
                        ),
                      ),
                      child: UserAvatar(
                        name: userName,
                        photoData: userPhotoData,
                        radius: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavLink extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  const _DesktopNavLink({
    required this.label,
    required this.isSelected,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = AppColors.priceColor(isDark);
    final inactiveColor = theme.colorScheme.onSurfaceVariant;

    return Material(
      color: isSelected
          ? theme.colorScheme.primaryContainer.withValues(
              alpha: isDark ? 0.65 : 0.7,
            )
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: AppColors.popColor(isDark),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: TextStyle(
                      color: AppColors.popForeground(isDark),
                      fontSize: 10.5,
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
