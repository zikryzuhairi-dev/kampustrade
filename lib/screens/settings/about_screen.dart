import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/kampustrade_logo.dart';
import '../../widgets/stitch_app_bar_button.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const StitchBackButton(),
        title: const Text('About KampusTrade'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: KampusTradeLogo(
                      size: 84,
                      borderRadius: 22,
                      showBorder: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version ${AppConstants.appVersion}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppColors.numericFeatures,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Info Card 1: Our Campus Mission
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Our Campus Mission',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.priceColor(isDark),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Built by students, for campus. KampusTrade helps university students turn pre-loved items and everyday skills into extra income while keeping campus trading local and affordable.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info Card 2: Zero-Commission Promise
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Zero-Commission Promise',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.priceColor(isDark),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Basic listings are 100% free with zero platform commission. Optional RM5/week Featured Ad boosts via DuitNow QR help sustain the platform and keep campus trading free for everyone.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info Card 3: Campus Anti-Scam Safety
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Campus Anti-Scam Safety',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.priceColor(isDark),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Protected by .edu.my campus email verification, two-party 4-digit Safe-Zone Meetup PIN confirmation, on-device Chat Scam Shield alerts, community scam reporting, and verified 1-5 star mutual trade ratings.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    AppConstants.communityTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFeatures: AppColors.numericFeatures,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
