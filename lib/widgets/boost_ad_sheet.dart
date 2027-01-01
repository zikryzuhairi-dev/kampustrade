import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/image_helper.dart';
import '../models/listing_model.dart';
import '../providers/auth_provider.dart';
import '../providers/listing_provider.dart';

// AI-assisted: Google Antigravity, see AI Log #6
Future<void> showBoostAdSheet(BuildContext context, ListingModel listing) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _BoostAdModal(listing: listing),
  );
}

class _BoostAdModal extends StatefulWidget {
  final ListingModel listing;

  const _BoostAdModal({required this.listing});

  @override
  State<_BoostAdModal> createState() => _BoostAdModalState();
}

class _BoostAdModalState extends State<_BoostAdModal> {
  final _formKey = GlobalKey<FormState>();
  final _receiptRefController = TextEditingController();
  late final String _orderRef;

  String _paymentMethod = 'DuitNow QR';
  String _receiptImageData = '';

  static const List<String> _paymentMethods = [
    'DuitNow QR',
    "Touch 'n Go eWallet",
    'Online Banking (FPX)',
  ];

  @override
  void initState() {
    super.initState();
    final rand = 1000 + Random.secure().nextInt(9000);
    _orderRef = 'KT-BOOST-$rand';
  }

  @override
  void dispose() {
    _receiptRefController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    try {
      final dataUri = await ImageHelper.showImageSourcePicker(
        context,
        maxDimension: 640,
        quality: 60,
      );
      if (dataUri != null && mounted) {
        setState(() => _receiptImageData = dataUri);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  Future<void> _confirmBoost() async {
    if (!_formKey.currentState!.validate()) return;
    if (_receiptImageData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your RM5.00 payment receipt screenshot.'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final sellerId = auth.currentUid;
    final sellerName = auth.currentUser?.fullName ?? 'Verified Student';
    if (sellerId == null) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<ListingProvider>().boostListingWithReceipt(
            listing: widget.listing,
            sellerId: sellerId,
            sellerName: sellerName,
            paymentMethod: _paymentMethod,
            referenceCode: _orderRef,
            receiptRef: _receiptRefController.text.trim(),
            receiptImageData: _receiptImageData,
          );
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '"${widget.listing.title}" is now Featured on Campus for 7 days. Receipt $_orderRef recorded.',
          ),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not activate Featured Ad: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ListingProvider>().isLoading;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final receiptBytes = _receiptImageData.isNotEmpty
        ? ImageHelper.decodeDataUri(_receiptImageData)
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.popColor(isDark),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: AppColors.popForeground(isDark),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Boost Listing to Featured',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'RM${AppConstants.featuredAdPriceRm.toStringAsFixed(2)} for ${AppConstants.featuredAdDays} Days • DuitNow QR',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFeatures: AppColors.numericFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // DuitNow QR Payment Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFED2E67),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'DuitNow QR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppConstants.duitNowMerchantName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          'RM${AppConstants.featuredAdPriceRm.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.priceColor(isDark),
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppColors.numericFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (dialogCtx) => Dialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxHeight: 420,
                                        maxWidth: 320,
                                      ),
                                      child: Image.asset(
                                        AppConstants.duitNowQrAssetPath,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.qr_code_2_rounded,
                                          size: 200,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Scan RM${AppConstants.featuredAdPriceRm.toStringAsFixed(2)} • Ref: $_orderRef',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontFeatures: AppColors.numericFeatures,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogCtx),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 210,
                          height: 270,
                          color: Colors.white,
                          padding: const EdgeInsets.all(4),
                          child: Image.asset(
                            AppConstants.duitNowQrAssetPath,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 112,
                                  color: AppColors.textPrimary,
                                ),
                                Text(
                                  'Scan via MAE / TNG / Bank',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap QR to enlarge for easier scanning',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Order Ref: $_orderRef',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppColors.numericFeatures,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: _orderRef));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order reference copied.'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppColors.priceColor(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pinned in "Featured on Campus" for 7 days. Helps keep basic listings 100% free for students.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Payment App Selector
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                items: _paymentMethods
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _paymentMethod = val);
                },
              ),
              const SizedBox(height: 12),

              // Receipt Reference Input
              TextFormField(
                controller: _receiptRefController,
                textInputAction: TextInputAction.done,
                style: const TextStyle(fontFeatures: AppColors.numericFeatures),
                decoration: const InputDecoration(
                  labelText: 'Bank / e-Wallet Reference No.',
                  hintText: 'e.g. DN2026123100482',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 4) {
                    return 'Enter the reference number from your receipt';
                  }
                  if (val.trim().length > 80) {
                    return 'Reference number must be 80 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Receipt Screenshot Uploader
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickReceipt,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: receiptBytes != null
                          ? AppColors.successGreen
                          : theme.colorScheme.outlineVariant,
                      width: receiptBytes != null ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (receiptBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            receiptBytes,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.upload_file_rounded,
                            color: AppColors.priceColor(isDark),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              receiptBytes != null
                                  ? 'Payment Receipt Attached'
                                  : 'Upload Payment Receipt',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: receiptBytes != null
                                    ? AppColors.successGreen
                                    : null,
                              ),
                            ),
                            Text(
                              receiptBytes != null
                                  ? 'Tap to replace screenshot'
                                  : 'Screenshot of your RM5.00 DuitNow transfer',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        receiptBytes != null
                            ? Icons.check_circle_rounded
                            : Icons.chevron_right_rounded,
                        color: receiptBytes != null
                            ? AppColors.successGreen
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Submit Button
              ElevatedButton.icon(
                onPressed: isLoading ? null : _confirmBoost,
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.popForeground(isDark),
                        ),
                      )
                    : const Text(
                        'Submit Receipt & Boost (RM5.00)',
                        maxLines: 1,
                        softWrap: false,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
