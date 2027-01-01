import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/image_helper.dart';
import '../../models/safety_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/safety_provider.dart';
import '../../widgets/center_action_nav_bar.dart';
import '../../widgets/desktop_top_nav_bar.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/safety_widgets.dart';
import '../../widgets/custom_app_bar_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeProfilePhoto(BuildContext context) async {
    try {
      final dataUri = await ImageHelper.showImageSourcePicker(
        context,
        maxDimension: 360,
        quality: 60,
      );
      if (dataUri == null || !context.mounted) return;
      await context.read<AuthProvider>().updateProfilePhoto(dataUri);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated.'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final uid = auth.currentUid;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

    final displayName = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName
        : 'Verified Student';
    final matricId =
        (user?.matricId.isNotEmpty ?? false) ? user!.matricId : 'S7XXXX';
    final totalEarned = user?.totalEarned ?? 0.0;
    final completedTrades = user?.completedTrades ?? 0;

    final scrollView = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        isDesktop ? 24 : 14,
        20,
        isDesktop ? 40 : CenterActionNavBar.reservedScrollPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EmailVerificationBanner(),
          if (isDesktop)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.settings);
                  },
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: const Text(
                    'Settings',
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ],
            ),

          // Editable User Header
          Center(
            child: Semantics(
              button: true,
              label: 'Change profile photo',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _changeProfilePhoto(context),
                child: Stack(
                  children: [
                    UserAvatar(
                      name: displayName,
                      photoData: user?.photoBase64 ?? '',
                      radius: 44,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.popColor(isDark),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.scaffoldBackgroundColor,
                            width: 2.5,
                          ),
                        ),
                        child: Icon(
                          Icons.camera_alt_outlined,
                          size: 14,
                          color: AppColors.popForeground(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),

          // Trust Tier + Star Rating + Matric ID
          TrustRatingRow(user: user, centered: true),
          const SizedBox(height: 6),
          Text(
            matricId,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontFeatures: AppColors.numericFeatures,
            ),
          ),
          const SizedBox(height: 20),

          // 30% Brand Secondary Highlighted SDG 8 Economic Impact Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lagoonTeal,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.popMarigoldSoft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'My Campus Impact',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ImpactStatTile(
                        value:
                            'RM${totalEarned.toStringAsFixed(totalEarned % 1 == 0 ? 0 : 2)}',
                        label: 'Total Earned',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ImpactStatTile(
                        value: '$completedTrades',
                        label: 'Completed Trades',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Action Rows with Lagoon Wash Icon Wells (matching Stitch Profile.html)
          StreamBuilder<int>(
            stream: uid == null
                ? Stream.value(0)
                : context.read<ChatProvider>().unreadChatsCountStream(uid),
            builder: (context, snap) {
              final unread = snap.data ?? 0;
              return _ProfileActionCard(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Active Chats',
                badgeCount: unread,
                usePopBadge: true,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.activeChats);
                },
              );
            },
          ),
          const SizedBox(height: 10),
          _ProfileActionCard(
            icon: Icons.bookmark_border_rounded,
            title: 'Saved Items',
            badgeCount: user?.savedListingIds.length ?? 0,
            usePopBadge: false,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.savedItems);
            },
          ),
          const SizedBox(height: 10),
          _ProfileActionCard(
            icon: Icons.eco_outlined,
            title: 'About KampusTrade',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.about);
            },
          ),
          if (uid != null) ...[
            const SizedBox(height: 20),
            Text('Verified Trade Reviews', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            StreamBuilder<List<ReviewModel>>(
              stream: context.read<SafetyProvider>().reviewsForUserStream(uid),
              builder: (context, revSnap) {
                final reviews = revSnap.data ?? [];
                if (reviews.isEmpty) {
                  return Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'Complete a Safe-Zone PIN trade to earn verified student star ratings.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  );
                }
                final visible = reviews.take(3).toList();
                return Column(
                  children: [
                    for (final rev in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        rev.reviewerName,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: AppColors.popColor(isDark),
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${rev.rating}.0',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontFeatures:
                                                AppColors.numericFeatures,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${rev.listingTitle} • ${DateFormat('d MMM yyyy').format(rev.createdAt)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                if (rev.comment.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    rev.comment,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Profile'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: StitchAppBarButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'Settings',
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.settings);
                    },
                  ),
                ),
              ],
            ),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: scrollView,
              ),
            )
          : scrollView,
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int badgeCount;
  final bool usePopBadge;
  final VoidCallback onTap;

  const _ProfileActionCard({
    required this.icon,
    required this.title,
    this.badgeCount = 0,
    this.usePopBadge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wellBg = isDark ? AppColors.darkSurfaceSubtle : AppColors.lagoonWash;
    final wellFg = AppColors.priceColor(isDark);

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: wellBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 20, color: wellFg),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badgeCount > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Badge.count(
                  count: badgeCount,
                  backgroundColor: usePopBadge
                      ? AppColors.popColor(isDark)
                      : AppColors.lagoonTeal,
                  textColor: usePopBadge
                      ? AppColors.popForeground(isDark)
                      : Colors.white,
                ),
              ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _ImpactStatTile extends StatelessWidget {
  final String value;
  final String label;

  const _ImpactStatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.priceColor(isDark),
              fontFeatures: AppColors.numericFeatures,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
