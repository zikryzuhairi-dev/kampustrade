import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/offer_provider.dart';
import '../widgets/center_action_nav_bar.dart';
import '../widgets/desktop_top_nav_bar.dart';
import '../widgets/listing_card.dart';
import '../widgets/live_notification_listener.dart';
import '../widgets/safety_widgets.dart';
import 'hub/my_hub_screen.dart';
import 'marketplace/explore_screen.dart';
import 'marketplace/home_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _desktopSearchController =
      TextEditingController();
  int _selectedIndex = 0;
  String _desktopSearchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().initAuth();
      }
    });
  }

  @override
  void dispose() {
    _desktopSearchController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _openSellForm() async {
    final verified = await ensureEmailVerifiedOrPrompt(
      context,
      actionLabel: 'post a listing',
    );
    if (!verified || !mounted) return;
    Navigator.pushNamed(context, AppRoutes.form);
  }

  Future<void> _handleLogout() async {
    Navigator.pop(context); // close drawer
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final uid = auth.currentUid;
    final theme = Theme.of(context);
    // AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

    final pages = [
      HomeScreen(
        onOpenDrawer: _openDrawer,
        externalSearchQuery: isDesktop ? _desktopSearchQuery : '',
      ),
      ExploreScreen(
        externalSearchQuery: isDesktop ? _desktopSearchQuery : '',
      ),
      const MyHubScreen(),
      const ProfileScreen(),
    ];

    return StreamBuilder<int>(
      stream: uid == null
          ? Stream.value(0)
          : context.read<OfferProvider>().pendingIncomingCountStream(uid),
      builder: (context, offerSnap) {
        final pendingOffers = offerSnap.data ?? 0;

        return StreamBuilder<int>(
          stream: uid == null
              ? Stream.value(0)
              : context.read<ChatProvider>().unreadChatsCountStream(uid),
          builder: (context, chatSnap) {
            final unreadChats = chatSnap.data ?? 0;

            return LiveNotificationListener(
              onOpenOffersTab: () => setState(() => _selectedIndex = 2),
              child: Scaffold(
              key: _scaffoldKey,
              extendBody: !isDesktop,
              appBar: isDesktop
                  ? DesktopTopNavBar(
                      selectedIndex: _selectedIndex,
                      onTabSelected: (idx) =>
                          setState(() => _selectedIndex = idx),
                      onSellTap: _openSellForm,
                      onChatsTap: () {
                        Navigator.pushNamed(context, AppRoutes.activeChats);
                      },
                      searchController: _desktopSearchController,
                      onSearchChanged: (val) {
                        setState(() => _desktopSearchQuery = val);
                      },
                      onSearchSubmitted: (val) {
                        setState(() {
                          _desktopSearchQuery = val;
                          if (_selectedIndex != 0 && _selectedIndex != 1) {
                            _selectedIndex = 1;
                          }
                        });
                      },
                      onSearchCleared: () {
                        _desktopSearchController.clear();
                        setState(() => _desktopSearchQuery = '');
                      },
                      unreadChatsCount: unreadChats,
                      pendingOffersCount: pendingOffers,
                      userName: user?.fullName ?? AppConstants.appName,
                      userPhotoData: user?.photoBase64 ?? '',
                    )
                  : null,
              drawer: isDesktop
                  ? null
                  : Drawer(
                      backgroundColor: theme.colorScheme.surface,
                      child: SafeArea(
                        child: Column(
                          children: [
                            // 30% Brand Secondary Lagoon Teal Header
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                              decoration: const BoxDecoration(
                                color: AppColors.lagoonTeal,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  UserAvatar(
                                    name: user?.fullName ?? AppConstants.appName,
                                    photoData: user?.photoBase64 ?? '',
                                    radius: 28,
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppColors.lagoonTeal,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    user?.fullName ?? 'Verified Student',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${user?.matricId ?? 'S7XXXX'} • ${user?.email ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.lagoonWash,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      fontFeatures: AppColors.numericFeatures,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                children: [
                                  _DrawerNavItem(
                                    icon: Icons.home_outlined,
                                    activeIcon: Icons.home_rounded,
                                    label: 'Home Feed',
                                    selected: _selectedIndex == 0,
                                    onTap: () {
                                      setState(() => _selectedIndex = 0);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.explore_outlined,
                                    activeIcon: Icons.explore_rounded,
                                    label: 'Explore & Search',
                                    selected: _selectedIndex == 1,
                                    onTap: () {
                                      setState(() => _selectedIndex = 1);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.storefront_outlined,
                                    activeIcon: Icons.storefront_rounded,
                                    label: 'My Hub',
                                    selected: _selectedIndex == 2,
                                    badgeCount: pendingOffers,
                                    onTap: () {
                                      setState(() => _selectedIndex = 2);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.add_circle_outline,
                                    activeIcon: Icons.add_circle_rounded,
                                    label: 'Sell an Item',
                                    selected: false,
                                    accentHighlight: true,
                                    onTap: () {
                                      Navigator.pop(context);
                                      _openSellForm();
                                    },
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 8,
                                    ),
                                    child: Divider(),
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.chat_bubble_outline,
                                    activeIcon: Icons.chat_bubble_rounded,
                                    label: 'Active Chats',
                                    selected: false,
                                    badgeCount: unreadChats,
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.activeChats,
                                      );
                                    },
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.bookmark_border,
                                    activeIcon: Icons.bookmark,
                                    label: 'Saved Items',
                                    selected: false,
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.savedItems,
                                      );
                                    },
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 8,
                                    ),
                                    child: Divider(),
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.settings_outlined,
                                    activeIcon: Icons.settings_rounded,
                                    label: 'Settings',
                                    selected: false,
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.settings,
                                      );
                                    },
                                  ),
                                  _DrawerNavItem(
                                    icon: Icons.info_outline,
                                    activeIcon: Icons.info_rounded,
                                    label: 'About KampusTrade',
                                    selected: false,
                                    onTap: () {
                                      Navigator.pop(context);
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.about,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                              child: _DrawerNavItem(
                                icon: Icons.logout_rounded,
                                activeIcon: Icons.logout_rounded,
                                label: 'Logout',
                                selected: false,
                                isDestructive: true,
                                onTap: _handleLogout,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    HeroMode(
                      enabled: _selectedIndex == i,
                      child: pages[i],
                    ),
                ],
              ),
              bottomNavigationBar: isDesktop
                  ? null
                  : CenterActionNavBar(
                      selectedIndex: _selectedIndex,
                      pendingOffersCount: pendingOffers,
                      onTabSelected: (idx) =>
                          setState(() => _selectedIndex = idx),
                      onCenterActionTap: _openSellForm,
                    ),
            ),
            );
          },
        );
      },
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool isDestructive;
  final bool accentHighlight;
  final int badgeCount;
  final VoidCallback onTap;

  const _DrawerNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    this.isDestructive = false,
    this.accentHighlight = false,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color fgColor;
    Color bgColor;
    if (isDestructive) {
      fgColor = AppColors.destructiveColor(isDark);
      bgColor = Colors.transparent;
    } else if (accentHighlight) {
      fgColor = AppColors.popForeground(isDark);
      bgColor = isDark
          ? AppColors.popMarigoldDark.withValues(alpha: 0.92)
          : AppColors.popMarigold;
    } else if (selected) {
      fgColor = AppColors.priceColor(isDark);
      bgColor = theme.colorScheme.primaryContainer.withValues(
        alpha: isDark ? 0.65 : 0.72,
      );
    } else {
      fgColor = theme.colorScheme.onSurface;
      bgColor = Colors.transparent;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(selected ? activeIcon : icon, color: fgColor, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          selected || accentHighlight || isDestructive
                              ? FontWeight.w700
                              : FontWeight.w600,
                      color: fgColor,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Badge.count(
                    count: badgeCount,
                    backgroundColor: AppColors.popColor(isDark),
                    textColor: AppColors.popForeground(isDark),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
