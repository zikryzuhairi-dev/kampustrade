import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/image_helper.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/custom_app_bar_button.dart';

class AddEditListingScreen extends StatefulWidget {
  final ListingModel? existingListing;

  const AddEditListingScreen({super.key, this.existingListing});

  @override
  State<AddEditListingScreen> createState() => _AddEditListingScreenState();
}

class _AddEditListingScreenState extends State<AddEditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descController;
  late final TextEditingController _imageUrlController;

  late ListingType _selectedType;
  late String _selectedCategory;
  late String _selectedCondition;
  late String _selectedMeetupZone;
  String _pickedDataUri = '';
  bool _showUrlField = false;

  bool get _isEditing => widget.existingListing != null;

  String get _effectiveImage => _pickedDataUri.isNotEmpty
      ? _pickedDataUri
      : _imageUrlController.text.trim();

  @override
  void initState() {
    super.initState();
    final item = widget.existingListing;
    _titleController = TextEditingController(text: item?.title ?? '');
    _priceController = TextEditingController(
      text: item != null
          ? item.price.toStringAsFixed(item.price % 1 == 0 ? 0 : 2)
          : '',
    );
    _descController = TextEditingController(text: item?.description ?? '');

    final existingImg = item?.imageUrl ?? '';
    if (ImageHelper.isDataUri(existingImg)) {
      _pickedDataUri = existingImg;
      _imageUrlController = TextEditingController();
    } else {
      _imageUrlController = TextEditingController(text: existingImg);
      _showUrlField = existingImg.isNotEmpty;
    }

    _selectedType = item?.type ?? ListingType.goods;

    final validCategories = _categoriesForType(_selectedType);
    if (item != null && validCategories.contains(item.category)) {
      _selectedCategory = item.category;
    } else {
      _selectedCategory = validCategories.first;
    }

    _selectedCondition =
        item != null && AppConstants.conditions.contains(item.condition)
            ? item.condition
            : (_selectedType == ListingType.service
                ? 'Service Session'
                : 'Good');

    _selectedMeetupZone =
        item != null && AppConstants.meetupZones.contains(item.meetupZone)
            ? item.meetupZone
            : AppConstants.meetupZones.first;
  }

  List<String> _categoriesForType(ListingType type) {
    return type == ListingType.goods
        ? AppConstants.goodsCategories
        : AppConstants.serviceCategories;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final dataUri = await ImageHelper.showImageSourcePicker(context);
      if (dataUri != null && mounted) {
        setState(() {
          _pickedDataUri = dataUri;
          _imageUrlController.clear();
          _showUrlField = false;
        });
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

  // AI-assisted: Gemini, see AI Log #3
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final sellerId = auth.currentUid;
    final rawName = auth.currentUser?.fullName.trim() ?? '';
    final sellerName = rawName.isNotEmpty ? rawName : 'Verified Student';

    if (sellerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please log in again.'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<ListingProvider>();
    final parsedPrice = double.parse(_priceController.text.trim());

    try {
      if (_isEditing) {
        await provider.updateListing(
          listingId: widget.existingListing!.id,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          price: parsedPrice,
          type: _selectedType,
          category: _selectedCategory,
          condition: _selectedCondition,
          meetupZone: _selectedMeetupZone,
          imageUrl: _effectiveImage,
        );
      } else {
        await provider.addListing(
          sellerId: sellerId,
          sellerName: sellerName,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          price: parsedPrice,
          type: _selectedType,
          category: _selectedCategory,
          condition: _selectedCondition,
          meetupZone: _selectedMeetupZone,
          imageUrl: _effectiveImage,
        );
      }

      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Listing updated successfully.'
                : 'Listing published to KampusTrade.',
          ),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Error saving listing: $e'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ListingProvider>().isLoading;
    final categories = _categoriesForType(_selectedType);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasImage = _effectiveImage.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const StitchBackButton(),
        title: Text(_isEditing ? 'Edit Listing' : 'Sell Item or Service'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Interactive Upload Photo Box
              Semantics(
                button: true,
                label: 'Upload listing photo from camera or gallery',
                child: InkWell(
                  onTap: _pickPhoto,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 168,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                        width: 1.3,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ListingImage(
                          imageUrl: _effectiveImage,
                          category: _selectedCategory,
                          type: _selectedType,
                          borderRadius: 0,
                          iconSize: 44,
                        ),
                        if (!hasImage)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              color: theme.colorScheme.surface
                                  .withValues(alpha: 0.92),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Upload Photo (Camera / Gallery)',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor:
                                      AppColors.darkBg.withValues(alpha: 0.72),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    tooltip: 'Change Photo',
                                    onPressed: _pickPhoto,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor:
                                      AppColors.darkBg.withValues(alpha: 0.72),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    tooltip: 'Remove Photo',
                                    onPressed: () {
                                      setState(() {
                                        _pickedDataUri = '';
                                        _imageUrlController.clear();
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    setState(() => _showUrlField = !_showUrlField);
                  },
                  icon: const Icon(Icons.link_rounded, size: 16),
                  label: Text(
                    _showUrlField
                        ? 'Hide Image URL'
                        : 'Or paste an Image URL',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              if (_showUrlField) ...[
                TextFormField(
                  controller: _imageUrlController,
                  keyboardType: TextInputType.url,
                  onChanged: (_) => setState(() => _pickedDataUri = ''),
                  decoration: const InputDecoration(
                    labelText: 'Image URL (Optional)',
                    hintText: 'https://example.com/photo.jpg',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final trimmed = v.trim();
                    if (trimmed.length > 2048) {
                      return 'Image URL must be 2048 characters or less';
                    }
                    if (!ImageHelper.isNetworkUrl(trimmed)) {
                      return 'URL must start with http:// or https://';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),

              // Goods vs Services Segmented Toggle
              SegmentedButton<ListingType>(
                segments: const [
                  ButtonSegment(
                    value: ListingType.goods,
                    label: Text('Goods', maxLines: 1, softWrap: false),
                    icon: Icon(Icons.inventory_2_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: ListingType.service,
                    label: Text('Services', maxLines: 1, softWrap: false),
                    icon: Icon(Icons.handyman_outlined, size: 18),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (val) {
                  final nextType = val.first;
                  setState(() {
                    _selectedType = nextType;
                    _selectedCategory = _categoriesForType(nextType).first;
                    if (nextType == ListingType.service) {
                      _selectedCondition = 'Service Session';
                    } else if (_selectedCondition == 'Service Session') {
                      _selectedCondition = 'Good';
                    }
                  });
                },
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Product name or service title',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  if (v.trim().length > 150) {
                    return 'Title must be 150 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Category Dropdown
              DropdownButtonFormField<String>(
                key: ValueKey('cat_${_selectedType.name}_$_selectedCategory'),
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: categories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 14),

              // Price (RM) & Condition
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(
                        fontFeatures: AppColors.numericFeatures,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price (RM)',
                        hintText: '0.00',
                        prefixText: 'RM ',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Enter price';
                        }
                        final parsed = double.tryParse(v.trim());
                        if (parsed == null || parsed <= 0) {
                          return 'Must be > 0';
                        }
                        if (parsed > 1000000) {
                          return 'Price is too high';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('cond_$_selectedCondition'),
                      initialValue: _selectedCondition,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Condition',
                      ),
                      items: AppConstants.conditions
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCondition = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Meetup Zone Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedMeetupZone,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Meetup Zone',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                items: AppConstants.meetupZones
                    .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedMeetupZone = val);
                },
              ),
              const SizedBox(height: 14),

              // Description
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText:
                      'Describe item condition, included accessories, or service details.',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 10) {
                    return 'Please enter at least 10 characters';
                  }
                  if (v.trim().length > 3000) {
                    return 'Description must be 3000 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 10% Loud Pop Submit Button
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isLoading
                      ? const []
                      : AppColors.popShadow(isDark: isDark),
                ),
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.popForeground(isDark),
                          ),
                        )
                      : Text(
                          _isEditing ? 'Update Listing' : 'Submit Listing',
                          maxLines: 1,
                          softWrap: false,
                        ),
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
