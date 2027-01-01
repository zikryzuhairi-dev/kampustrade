import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/scam_shield.dart';
import '../models/offer_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/offer_provider.dart';
import '../providers/safety_provider.dart';

/// Compact verification reminder banner shown when the signed-in student has
/// not yet clicked their Firebase verification email link.
class EmailVerificationBanner extends StatefulWidget {
  const EmailVerificationBanner({super.key});

  @override
  State<EmailVerificationBanner> createState() =>
      _EmailVerificationBannerState();
}

class _EmailVerificationBannerState extends State<EmailVerificationBanner> {
  bool _busy = false;

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().sendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent. Check your campus inbox.'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _busy = true);
    try {
      final verified =
          await context.read<AuthProvider>().reloadEmailVerificationStatus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verified
                ? 'Campus email verified! Posting, chat, and offers are unlocked.'
                : 'Still unverified. Click the link in your email, then tap Refresh.',
          ),
          backgroundColor:
              verified ? AppColors.successGreen : AppColors.warningAmber,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated || auth.isEmailVerified) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.popMarigoldDark.withValues(alpha: 0.16)
            : AppColors.popMarigoldSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.popColor(isDark).withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                size: 18,
                color: isDark
                    ? AppColors.popMarigoldDark
                    : AppColors.popMarigoldShadow,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Verify your email to post, chat, or make offers',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              SizedBox(
                height: 34,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: _busy ? null : _resend,
                  child: const Text('Resend Link', maxLines: 1, softWrap: false),
                ),
              ),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: _busy ? null : _refresh,
                  child: const Text("I've Verified", maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Checks if the signed-in student's email is verified before allowing
/// posting, chatting, or making offers. Prompts with Resend/Refresh if not.
// AI-assisted: Google Antigravity, see AI Log #6
Future<bool> ensureEmailVerifiedOrPrompt(
  BuildContext context, {
  String actionLabel = 'continue',
}) async {
  final auth = context.read<AuthProvider>();
  if (auth.isEmailVerified) return true;

  final refreshedNow = await auth.reloadEmailVerificationStatus();
  if (refreshedNow) return true;
  if (!context.mounted) return false;

  final email = auth.currentUser?.email ?? 'your email';
  await showDialog<void>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.lagoonTeal),
          SizedBox(width: 8),
          Expanded(child: Text('Verify Campus Email')),
        ],
      ),
      content: Text(
        'To protect students from fake scam accounts, please verify $email before you $actionLabel.\n\nCheck your inbox (or spam folder) for the Firebase verification link, then tap "I\'ve Verified".',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: const Text('Later'),
        ),
        OutlinedButton(
          onPressed: () async {
            try {
              await auth.sendVerificationEmail();
              if (dialogCtx.mounted) {
                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                  const SnackBar(
                    content: Text('Verification email resent.'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              }
            } catch (e) {
              if (dialogCtx.mounted) {
                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: AppColors.dangerRed,
                  ),
                );
              }
            }
          },
          child: const Text('Resend', maxLines: 1, softWrap: false),
        ),
        ElevatedButton(
          onPressed: () async {
            final ok = await auth.reloadEmailVerificationStatus();
            if (!dialogCtx.mounted) return;
            if (ok) {
              Navigator.pop(dialogCtx);
            } else {
              ScaffoldMessenger.of(dialogCtx).showSnackBar(
                const SnackBar(
                  content: Text('Email not verified yet. Please click the link first.'),
                  backgroundColor: AppColors.warningAmber,
                ),
              );
            }
          },
          child: const Text("I've Verified", maxLines: 1, softWrap: false),
        ),
      ],
    ),
  );

  return context.mounted && context.read<AuthProvider>().isEmailVerified;
}

/// Reusable trust badge & live star rating strip for Seller cards and Profile.
class TrustRatingRow extends StatelessWidget {
  final UserModel? user;
  final bool centered;

  const TrustRatingRow({
    super.key,
    required this.user,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trades = user?.completedTrades ?? 0;
    final ratingCount = user?.ratingCount ?? 0;
    final avgRating = user?.averageRating ?? 0.0;
    final label = user?.trustBadgeLabel ?? 'Verified Student';
    final isVerified = user?.isEmailVerified ?? false;

    return Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isVerified
                ? AppColors.lagoonTeal
                : (isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isVerified ? Icons.verified_user_rounded : Icons.shield_outlined,
                size: 12,
                color: isVerified
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: isVerified
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (ratingCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.popMarigoldDark.withValues(alpha: 0.20)
                  : AppColors.popMarigoldSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: isDark
                      ? AppColors.popMarigoldDark
                      : AppColors.popMarigoldShadow,
                ),
                const SizedBox(width: 3),
                Text(
                  '${avgRating.toStringAsFixed(1)} ($ratingCount)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                    fontFeatures: AppColors.numericFeatures,
                  ),
                ),
              ],
            ),
          )
        else
          Text(
            trades > 0
                ? '$trades trade${trades == 1 ? '' : 's'}'
                : 'New student',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFeatures: AppColors.numericFeatures,
            ),
          ),
      ],
    );
  }
}

/// Modal bottom sheet to report a suspicious listing or user and optionally block them.
// AI-assisted: Google Antigravity, see AI Log #6
Future<void> showReportScamSheet({
  required BuildContext context,
  required String targetType, // 'listing' or 'user'
  required String targetId,
  required String targetUserId,
  required String targetLabel,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _ReportScamForm(
      targetType: targetType,
      targetId: targetId,
      targetUserId: targetUserId,
      targetLabel: targetLabel,
    ),
  );
}

class _ReportScamForm extends StatefulWidget {
  final String targetType;
  final String targetId;
  final String targetUserId;
  final String targetLabel;

  const _ReportScamForm({
    required this.targetType,
    required this.targetId,
    required this.targetUserId,
    required this.targetLabel,
  });

  @override
  State<_ReportScamForm> createState() => _ReportScamFormState();
}

class _ReportScamFormState extends State<_ReportScamForm> {
  final _formKey = GlobalKey<FormState>();
  final _detailsController = TextEditingController();
  String _selectedReason = ScamShield.reportReasons.first;
  bool _alsoBlockUser = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final uid = auth.currentUid;
    final name = auth.currentUser?.fullName ?? 'Verified Student';
    if (uid == null) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<SafetyProvider>().submitReport(
            reporterId: uid,
            reporterName: name,
            targetType: widget.targetType,
            targetId: widget.targetId,
            targetUserId: widget.targetUserId,
            reason: _selectedReason,
            details: _detailsController.text.trim(),
          );
      if (_alsoBlockUser && widget.targetUserId.isNotEmpty) {
        await auth.blockUser(widget.targetUserId);
      }

      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _alsoBlockUser
                ? 'Report submitted and user blocked.'
                : 'Report submitted. Thank you for keeping campus trading safe.',
          ),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<SafetyProvider>().isSubmitting;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_outlined, color: AppColors.dangerRed),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Report Suspicious Activity',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Reporting: ${widget.targetLabel}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedReason,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  prefixIcon: Icon(Icons.warning_amber_rounded),
                ),
                items: ScamShield.reportReasons
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedReason = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Extra Details (Optional)',
                  hintText: 'Share what happened to help protect other students.',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v != null && v.trim().length > 500) {
                    return 'Details must be 500 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Also block this user',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Hides their listings and prevents chat.',
                  style: TextStyle(fontSize: 12),
                ),
                value: _alsoBlockUser,
                onChanged: (v) => setState(() => _alsoBlockUser = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dangerRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting ? null : _submit,
                icon: const Icon(Icons.flag_rounded, size: 18),
                label: isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Submit Report', maxLines: 1, softWrap: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog allowing the seller to enter the buyer's 4-digit Meetup PIN to
/// verify a safe-zone handover and complete the trade.
// AI-assisted: Google Antigravity, see AI Log #6
Future<void> showConfirmHandoverDialog(
    BuildContext context,
    OfferModel offer,
    ) async {
  final messenger = ScaffoldMessenger.of(context);
  final offerProvider = context.read<OfferProvider>();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmHandoverDialog(
      offer: offer,
      offerProvider: offerProvider,
    ),
  );

  if (confirmed == true) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Handover verified! RM${offer.offeredPrice.toStringAsFixed(0)} added to your Campus Impact. You can now rate the buyer.',
        ),
        backgroundColor: AppColors.successGreen,
      ),
    );
  }
}

class _ConfirmHandoverDialog extends StatefulWidget {
  final OfferModel offer;
  final OfferProvider offerProvider;

  const _ConfirmHandoverDialog({
    required this.offer,
    required this.offerProvider,
  });

  @override
  State<_ConfirmHandoverDialog> createState() => _ConfirmHandoverDialogState();
}

class _ConfirmHandoverDialogState extends State<_ConfirmHandoverDialog> {
  final _pinCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      await widget.offerProvider.confirmMeetupHandover(
        offer: widget.offer,
        enteredCode: _pinCtrl.text.trim(),
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.pin_outlined, color: AppColors.lagoonTeal),
          SizedBox(width: 8),
          Expanded(child: Text('Confirm Safe-Zone Handover')),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ask ${widget.offer.buyerName} for their secret 4-digit Meetup PIN at the campus safe-zone after handing over "${widget.offer.listingTitle}".',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _pinCtrl,
              enabled: !_submitting,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 8,
                fontFeatures: AppColors.numericFeatures,
              ),
              decoration: const InputDecoration(
                labelText: '4-Digit Handover PIN',
                hintText: '0000',
              ),
              validator: (v) {
                if (v == null || !RegExp(r'^\d{4}$').hasMatch(v.trim())) {
                  return 'Enter the 4-digit numeric PIN';
                }
                return null;
              },
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.dangerRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _verify,
          child: _submitting
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Verify PIN', maxLines: 1, softWrap: false),
        ),
      ],
    );
  }
}


/// Interactive 1-5 star rating sheet for mutual post-trade student reviews.
// AI-assisted: Google Antigravity, see AI Log #6
Future<void> showRateTradeSheet({
  required BuildContext context,
  required OfferModel offer,
  required String peerName,
  required String peerRoleLabel, // 'Seller' or 'Buyer'
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _RateTradeForm(
      offer: offer,
      peerName: peerName,
      peerRoleLabel: peerRoleLabel,
    ),
  );
}

class _RateTradeForm extends StatefulWidget {
  final OfferModel offer;
  final String peerName;
  final String peerRoleLabel;

  const _RateTradeForm({
    required this.offer,
    required this.peerName,
    required this.peerRoleLabel,
  });

  @override
  State<_RateTradeForm> createState() => _RateTradeFormState();
}

class _RateTradeFormState extends State<_RateTradeForm> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  int _selectedStars = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final uid = auth.currentUid;
    final name = auth.currentUser?.fullName ?? 'Verified Student';
    if (uid == null) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<SafetyProvider>().submitTradeReview(
            offer: widget.offer,
            reviewerId: uid,
            reviewerName: name,
            stars: _selectedStars,
            comment: _commentController.text.trim(),
          );
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Rated ${widget.peerName} $_selectedStars star${_selectedStars == 1 ? '' : 's'}. Thanks for building campus trust!',
          ),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<SafetyProvider>().isSubmitting;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rate ${widget.peerRoleLabel}: ${widget.peerName}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Verified trade: ${widget.offer.listingTitle}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starNum = index + 1;
                final active = starNum <= _selectedStars;
                return IconButton(
                  iconSize: 38,
                  tooltip: '$starNum stars',
                  onPressed: () => setState(() => _selectedStars = starNum),
                  icon: Icon(
                    active ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: active
                        ? AppColors.popColor(isDark)
                        : theme.colorScheme.outline,
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _commentController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Short Review (Optional)',
                hintText: 'Punctual at safe-zone meetup, item as described.',
              ),
              validator: (v) {
                if (v != null && v.trim().length > 300) {
                  return 'Review must be 300 characters or less';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: isSubmitting ? null : _submit,
              icon: const Icon(Icons.star_rounded, size: 18),
              label: isSubmitting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.popForeground(isDark),
                      ),
                    )
                  : const Text(
                      'Submit Verified Rating',
                      maxLines: 1,
                      softWrap: false,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
