import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/stitch_app_bar_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user?.fullName ?? '');
    final matricCtrl = TextEditingController(text: user?.matricId ?? '');
    final phoneCtrl = TextEditingController(text: user?.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) {
                    if (v == null || v.trim().length < 2) {
                      return 'Enter your full name';
                    }
                    if (v.trim().length > 120) {
                      return 'Full name must be 120 characters or less';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: matricCtrl,
                  style: const TextStyle(
                    fontFeatures: AppColors.numericFeatures,
                  ),
                  decoration: const InputDecoration(labelText: 'Matric ID'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter your Matric ID';
                    }
                    if (v.trim().length > 50) {
                      return 'Matric ID must be 50 characters or less';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontFeatures: AppColors.numericFeatures,
                  ),
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (v) {
                    if (v == null || v.trim().length < 8) {
                      return 'Enter valid phone number';
                    }
                    if (v.trim().length > 30) {
                      return 'Phone number must be 30 characters or less';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                await auth.updateProfile(
                  fullName: nameCtrl.text.trim(),
                  matricId: matricCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                );
                if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
              } catch (e) {
                if (dialogCtx.mounted) {
                  ScaffoldMessenger.of(dialogCtx).showSnackBar(
                    SnackBar(
                      content: Text('Failed to save profile: $e'),
                      backgroundColor: AppColors.dangerRed,
                    ),
                  );
                }
              }
            },
            child: const Text('Save', maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    matricCtrl.dispose();
    phoneCtrl.dispose();

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    }
  }

  Future<void> _sendPasswordReset(BuildContext context) async {
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    if (email.isEmpty) return;

    try {
      await context.read<AuthProvider>().sendPasswordResetEmail(email);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset link sent to $email'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _showBlockedUsersDialog(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final blockedIds = auth.currentUser?.blockedUserIds ?? [];

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Blocked Users'),
        content: blockedIds.isEmpty
            ? const Text('You have not blocked any users.')
            : SizedBox(
                width: 320,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: blockedIds.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final blockedUid = blockedIds[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'User ${blockedUid.length > 8 ? blockedUid.substring(0, 8) : blockedUid}...',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          await auth.unblockUser(blockedUid);
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        },
                        child: const Text('Unblock'),
                      ),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Logout'),
        content:
            const Text('Are you sure you want to sign out of KampusTrade?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Logout', maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final blockedCount =
        context.watch<AuthProvider>().currentUser?.blockedUserIds.length ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final destructiveColor = AppColors.destructiveColor(isDark);
    final switchTrack =
        isDark ? AppColors.darkBrandTint : AppColors.lagoonTeal;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const StitchBackButton(),
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text(
                            'Dark Mode',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          secondary: const Icon(Icons.dark_mode_outlined),
                          activeThumbColor:
                              isDark ? AppColors.darkBg : Colors.white,
                          activeTrackColor: switchTrack,
                          value: themeProvider.isDarkMode,
                          onChanged: (val) {
                            context.read<ThemeProvider>().toggleTheme(val);
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text(
                            'Push Notifications',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'Chat messages, incoming offers, and meetup updates',
                            style: TextStyle(fontSize: 12),
                          ),
                          secondary: const Icon(Icons.notifications_outlined),
                          activeThumbColor:
                              isDark ? AppColors.darkBg : Colors.white,
                          activeTrackColor: switchTrack,
                          value: themeProvider.pushNotificationsEnabled,
                          onChanged: (val) async {
                            await context
                                .read<ThemeProvider>()
                                .togglePushNotifications(val);
                            if (val) {
                              final granted = await NotificationService.instance
                                  .requestPermission();
                              if (granted) {
                                await NotificationService.instance
                                    .showSystemNotification(
                                  title: 'KampusTrade Alerts Active',
                                  body:
                                      'You will receive live alerts for new chats and offers.',
                                );
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      granted
                                          ? 'Notifications enabled for chats and offers.'
                                          : 'Enable notification permission in Android Settings to see status-bar alerts.',
                                    ),
                                    backgroundColor: granted
                                        ? AppColors.successGreen
                                        : AppColors.warningAmber,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.person_outline_rounded),
                          title: const Text(
                            'Edit Profile',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showEditProfileDialog(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.lock_reset_rounded),
                          title: const Text(
                            'Reset Password',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _sendPasswordReset(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.block_outlined),
                          title: const Text(
                            'Blocked Users',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (blockedCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Text(
                                    '$blockedCount',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: AppColors.numericFeatures,
                                    ),
                                  ),
                                ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                          onTap: () => _showBlockedUsersDialog(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.info_outline_rounded),
                          title: const Text(
                            'About KampusTrade',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.about);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: destructiveColor,
                      side: BorderSide(color: destructiveColor, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Logout', maxLines: 1, softWrap: false),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
