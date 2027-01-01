import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Crisp 40x40 bordered square AppBar icon button matching the Stitch screens.
// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class StitchAppBarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? iconColor;
  final int badgeCount;

  const StitchAppBarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.surfaceWhite;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final fgColor = iconColor ?? theme.colorScheme.onSurface;

    return Tooltip(
      message: tooltip,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor, width: 1),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onPressed,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(icon, size: 20, color: fgColor),
                ),
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: AppColors.popColor(isDark),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: theme.scaffoldBackgroundColor,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: TextStyle(
                      color: AppColors.popForeground(isDark),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      fontFeatures: AppColors.numericFeatures,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bordered square back button used across pushed mobile Stitch screens.
class StitchBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const StitchBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: StitchAppBarButton(
        icon: Icons.arrow_back_rounded,
        tooltip: 'Back',
        onPressed: onPressed ?? () => Navigator.maybePop(context),
      ),
    );
  }
}
