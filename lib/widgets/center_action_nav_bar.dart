import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

/// Style 04 Floating Pill Bottom Navigation Bar with sculpted central cradle
/// and elevated Sunlit Marigold (+) Center Action Button for selling/listing.
// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class CenterActionNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCenterActionTap;
  final int pendingOffersCount;

  /// Reserve this much bottom padding on scrollable mobile screens so the
  static const double reservedScrollPadding = 112;

  const CenterActionNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onCenterActionTap,
    this.pendingOffersCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dockColor = isDark ? AppColors.darkSurface : AppColors.surfaceWhite;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    const double barHeight = 68;
    const double fabDiameter = 60;
    const double totalHeight = barHeight + 22;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SizedBox(
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Sculpted Pill Dock with smooth concave center notch
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: barHeight,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _NotchedPillDockPainter(
                      fillColor: dockColor,
                      borderColor: borderColor,
                      shadowColor: (isDark ? Colors.black : AppColors.textPrimary)
                          .withValues(alpha: isDark ? 0.50 : 0.08),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavTabButton(
                              label: 'Home',
                              icon: Icons.home_outlined,
                              activeIcon: Icons.home_rounded,
                              isSelected: selectedIndex == 0,
                              onTap: () => onTabSelected(0),
                            ),
                          ),
                          Expanded(
                            child: _NavTabButton(
                              label: 'Explore',
                              icon: Icons.explore_outlined,
                              activeIcon: Icons.explore_rounded,
                              isSelected: selectedIndex == 1,
                              onTap: () => onTabSelected(1),
                            ),
                          ),
                          // Reserve exact center cradle width for the (+) CTA
                          const SizedBox(width: 78),
                          Expanded(
                            child: _NavTabButton(
                              label: 'My Hub',
                              icon: Icons.storefront_outlined,
                              activeIcon: Icons.storefront_rounded,
                              isSelected: selectedIndex == 2,
                              badgeCount: pendingOffersCount,
                              onTap: () => onTabSelected(2),
                            ),
                          ),
                          Expanded(
                            child: _NavTabButton(
                              label: 'Profile',
                              icon: Icons.person_outline_rounded,
                              activeIcon: Icons.person_rounded,
                              isSelected: selectedIndex == 3,
                              onTap: () => onTabSelected(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Elevated 10% Loud Pop Sunlit Marigold Center Action Button (+ Sell)
              Positioned(
                top: 2,
                child: Semantics(
                  button: true,
                  label: 'Post new listing to sell',
                  child: Tooltip(
                    message: 'Sell Item or Service',
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onCenterActionTap();
                        },
                        child: Container(
                          width: fabDiameter,
                          height: fabDiameter,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.popColor(isDark),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                            boxShadow: AppColors.popShadow(isDark: isDark),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: AppColors.popForeground(isDark),
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavTabButton({
    required this.label,
    required this.icon,
    required this.activeIcon,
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
    final currentColor = isSelected ? activeColor : inactiveColor;

    final iconWidget = Icon(
      isSelected ? activeIcon : icon,
      size: 23,
      color: currentColor,
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label: badgeCount > 0 ? '$label, $badgeCount pending' : label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                badgeCount > 0
                    ? Badge.count(
                        count: badgeCount,
                        backgroundColor: AppColors.popColor(isDark),
                        textColor: AppColors.popForeground(isDark),
                        child: iconWidget,
                      )
                    : iconWidget,
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: currentColor,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 16 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(2),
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

// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class _NotchedPillDockPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;

  _NotchedPillDockPainter({
    required this.fillColor,
    required this.borderColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2;
    final cx = w / 2;

    // Smooth Style 04 concave valley cradling the elevated (+) button
    const double valleyHalfWidth = 54;
    const double valleyDepth = 25;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - valleyHalfWidth, 0)
      ..cubicTo(
        cx - valleyHalfWidth * 0.52,
        0,
        cx - valleyHalfWidth * 0.56,
        valleyDepth,
        cx,
        valleyDepth,
      )
      ..cubicTo(
        cx + valleyHalfWidth * 0.56,
        valleyDepth,
        cx + valleyHalfWidth * 0.52,
        0,
        cx + valleyHalfWidth,
        0,
      )
      ..lineTo(w - r, 0)
      ..arcToPoint(
        Offset(w - r, h),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..lineTo(r, h)
      ..arcToPoint(
        Offset(r, 0),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..close();

    // Soft lagoon-tinted elevation shadow
    canvas.drawShadow(path, shadowColor, 16, false);

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NotchedPillDockPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
