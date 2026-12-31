import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/listing_model.dart';
import '../providers/auth_provider.dart';
import '../providers/offer_provider.dart';

Future<void> showMakeOfferSheet({
  required BuildContext context,
  ListingModel? listing,
  String? listingId,
  String? listingTitle,
  double? listingPrice,
  String? sellerId,
  String? sellerName,
}) async {
  final effectiveTitle = listing?.title ?? listingTitle ?? 'Campus Listing';
  final effectivePrice = listing?.price ?? listingPrice ?? 0.0;
  final effectiveListingId = listing?.id ?? listingId ?? '';
  final effectiveSellerId = listing?.sellerId ?? sellerId ?? '';
  final effectiveSellerName =
      listing?.sellerName ?? sellerName ?? 'Verified Student';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) {
      return _MakeOfferForm(
        listing: listing,
        listingId: effectiveListingId,
        listingTitle: effectiveTitle,
        listingPrice: effectivePrice,
        sellerId: effectiveSellerId,
        sellerName: effectiveSellerName,
      );
    },
  );
}

class _MakeOfferForm extends StatefulWidget {
  final ListingModel? listing;
  final String listingId;
  final String listingTitle;
  final double listingPrice;
  final String sellerId;
  final String sellerName;

  const _MakeOfferForm({
    this.listing,
    required this.listingId,
    required this.listingTitle,
    required this.listingPrice,
    required this.sellerId,
    required this.sellerName,
  });

  @override
  State<_MakeOfferForm> createState() => _MakeOfferFormState();
}

class _MakeOfferFormState extends State<_MakeOfferForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.listingPrice > 0
          ? widget.listingPrice.toStringAsFixed(
              widget.listingPrice % 1 == 0 ? 0 : 2,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final buyerId = auth.currentUid;
    final rawName = auth.currentUser?.fullName.trim() ?? '';
    final buyerName = rawName.isNotEmpty ? rawName : 'Student Buyer';

    if (buyerId == null) return;
    if (buyerId == widget.sellerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot make an offer on your own listing.'),
        ),
      );
      return;
    }

    final offeredPrice = double.parse(_priceController.text.trim());
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final offerProvider = context.read<OfferProvider>();
      if (widget.listing != null) {
        await offerProvider.submitOffer(
          listing: widget.listing!,
          buyerId: buyerId,
          buyerName: buyerName,
          offeredPrice: offeredPrice,
          note: _noteController.text.trim(),
        );
      } else {
        await offerProvider.submitOfferFromChat(
          listingId: widget.listingId,
          listingTitle: widget.listingTitle,
          listingPrice: widget.listingPrice,
          sellerId: widget.sellerId,
          sellerName: widget.sellerName,
          buyerId: buyerId,
          buyerName: buyerName,
          offeredPrice: offeredPrice,
          note: _noteController.text.trim(),
        );
      }

      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Offer sent. Track its status in My Hub > Offers.'),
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
    final isLoading = context.watch<OfferProvider>().isLoading;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Make an Offer', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${widget.listingTitle} • Listed at RM${widget.listingPrice.toStringAsFixed(2)}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFeatures: AppColors.numericFeatures,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontFeatures: AppColors.numericFeatures),
              decoration: const InputDecoration(
                labelText: 'Your Offer Price (RM)',
                prefixText: 'RM ',
                prefixIcon: Icon(Icons.local_offer_outlined),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter your offer price';
                }
                final parsed = double.tryParse(val.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Offer price must be greater than RM 0';
                }
                if (parsed > 1000000) {
                  return 'Offer price is too high';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note to Seller (Optional)',
                hintText: 'Preferred meetup time or COD/DuitNow QR note',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
              validator: (val) {
                if (val != null && val.trim().length > 500) {
                  return 'Note must be 500 characters or less';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.popForeground(
                          theme.brightness == Brightness.dark,
                        ),
                      ),
                    )
                  : const Text(
                      'Submit Offer',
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
