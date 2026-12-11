import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/models/market_item.dart';
import '../../../core/services/market_service.dart';
import '../../../widgets/bottom_navigation.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final MarketService _marketService = MarketService();
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All',
    'Produce',
    'Seeds',
    'Fertilizer',
    'Machinery',
    'Equipment',
  ];

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _itemsStream;
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _itemsStream = _marketService.watchItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryTextColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Agro Market',
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : () => _showItemForm(),
              icon: const Icon(Icons.add, size: 18, color: Colors.white),
              label: const Text(
                'List',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAppColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isSaving) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEFEF),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) => setState(
                                () => _searchQuery = value.trim().toLowerCase(),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Search products, equipment...',
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        _categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primaryAppColor,
                      backgroundColor: const Color(0xFFEAEAEA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Colors.transparent),
                      ),
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCategoryIndex = index),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _itemsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _buildMessage(
                      'Could not load market listings: ${snapshot.error}',
                      icon: Icons.error_outline,
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final items = <MarketItem>[];
                  final invalidListings = <String>[];
                  for (final document in snapshot.data!.docs) {
                    try {
                      final item = MarketItem.fromDocument(document);
                      final category = _categories[_selectedCategoryIndex];
                      final matchesCategory =
                          category == 'All' || item.category == category;
                      final searchText =
                          '${item.title} ${item.category} ${item.location}'
                              .toLowerCase();
                      if (matchesCategory &&
                          searchText.contains(_searchQuery)) {
                        items.add(item);
                      }
                    } on FormatException catch (error) {
                      invalidListings.add('${document.id}: ${error.message}');
                    }
                  }

                  if (items.isEmpty && invalidListings.isEmpty) {
                    return _buildMessage(
                      snapshot.data!.docs.isEmpty
                          ? 'No listings yet. Add the first one.'
                          : 'No listings match your search.',
                      icon: Icons.storefront_outlined,
                    );
                  }

                  final currentUserId = FirebaseAuth.instance.currentUser?.uid;
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final item in items) ...[
                        _buildMarketItemCard(
                          item,
                          isOwner: item.ownerId == currentUserId,
                        ),
                        const SizedBox(height: 12),
                      ],
                      for (final error in invalidListings)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildMessage(
                            'Could not display listing $error',
                            icon: Icons.error_outline,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 2),
    );
  }

  Widget _buildMessage(String message, {required IconData icon}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketItemCard(MarketItem item, {required bool isOwner}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
            child: SizedBox(
              width: 110,
              height: 126,
              child: Image.memory(
                item.imageBytes,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: Color(0xFFE0E0E0),
                  child: Icon(Icons.broken_image_outlined, color: Colors.grey),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _buildTag(
                                item.category,
                                const Color(0xFFE8F5E9),
                                const Color(0xFF2E7D32),
                              ),
                              _buildTag(
                                item.listingType,
                                item.isRental
                                    ? const Color(0xFFE3F2FD)
                                    : const Color(0xFFFFF3E0),
                                item.isRental
                                    ? const Color(0xFF1565C0)
                                    : const Color(0xFFEF6C00),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isOwner)
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.more_vert, size: 20),
                          onSelected: (action) {
                            if (action == 'edit') {
                              _showItemForm(item: item);
                            } else if (action == 'delete') {
                              _confirmDelete(item);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit listing'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete listing'),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.price,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryAppColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          item.location,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _showItemForm({MarketItem? item}) async {
    if (_isSaving) return;
    final draft = await showDialog<MarketItemDraft>(
      context: context,
      builder: (context) => _MarketItemFormDialog(item: item),
    );
    if (draft == null || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _marketService.saveItem(
        id: item?.id,
        title: draft.title,
        category: draft.category,
        listingType: draft.listingType,
        price: draft.price,
        location: draft.location,
        image: draft.image,
      );
      if (mounted) {
        _showMessage(
          item == null ? 'Listing created.' : 'Listing updated.',
          icon: Icons.check_circle_outline,
        );
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          'Could not save listing: $error',
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDelete(MarketItem item) async {
    if (_isSaving) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('Delete "${item.title}" and its image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _marketService.deleteItem(item.id);
      if (mounted) {
        _showMessage('Listing deleted.', icon: Icons.check_circle_outline);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          'Could not delete listing: $error',
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message, {required IconData icon}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}

class MarketItemDraft {
  const MarketItemDraft({
    required this.title,
    required this.category,
    required this.listingType,
    required this.price,
    required this.location,
    required this.image,
  });

  final String title;
  final String category;
  final String listingType;
  final String price;
  final String location;
  final XFile? image;
}

class _MarketItemFormDialog extends StatefulWidget {
  const _MarketItemFormDialog({this.item});

  final MarketItem? item;

  @override
  State<_MarketItemFormDialog> createState() => _MarketItemFormDialogState();
}

class _MarketItemFormDialogState extends State<_MarketItemFormDialog> {
  static const _categories = [
    'Produce',
    'Seeds',
    'Fertilizer',
    'Machinery',
    'Equipment',
  ];
  static const _listingTypes = ['For Sale', 'For Rent'];

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _locationController;
  late String _category;
  late String _listingType;
  bool _listingTypeManuallySet = false;
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  String? _imageError;
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _titleController = TextEditingController(text: item?.title ?? '');
    _priceController = TextEditingController(text: item?.price ?? '');
    _locationController = TextEditingController(text: item?.location ?? '');
    _category = item?.category ?? _categories.first;
    _listingType = item?.listingType ?? _defaultListingType(_category);
    _listingTypeManuallySet = item != null;
  }

  String _defaultListingType(String category) =>
      category == 'Machinery' || category == 'Equipment'
      ? 'For Rent'
      : 'For Sale';

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Create listing' : 'Edit listing'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildImagePreview(),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _isPickingImage ? null : _pickImage,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    widget.item == null ? 'Choose image' : 'Change image',
                  ),
                ),
                if (_imageError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _imageError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final category in _categories)
                      DropdownMenuItem(value: category, child: Text(category)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _category = value;
                        if (!_listingTypeManuallySet) {
                          _listingType = _defaultListingType(value);
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _listingType,
                  decoration: const InputDecoration(
                    labelText: 'Listing Type',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final listingType in _listingTypes)
                      DropdownMenuItem(
                        value: listingType,
                        child: Text(listingType),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _listingType = value;
                        _listingTypeManuallySet = true;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: 'Price',
                    hintText: _listingType == 'For Rent'
                        ? 'e.g. LKR 3,500 / day'
                        : 'e.g. LKR 4,500 / 10kg',
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Location / seller',
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredValidator,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isPickingImage ? null : _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    final image = _selectedImage;
    final bytes = _imageBytes;
    final existingImageBytes = widget.item?.imageBytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: 150,
        child: image != null && bytes != null
            ? Image.memory(bytes, fit: BoxFit.cover)
            : existingImageBytes != null
            ? Image.memory(
                existingImageBytes,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: Color(0xFFE0E0E0),
                  child: Icon(Icons.broken_image_outlined, color: Colors.grey),
                ),
              )
            : const ColoredBox(
                color: Color(0xFFE0E0E0),
                child: Icon(Icons.add_photo_alternate_outlined, size: 40),
              ),
      ),
    );
  }

  Future<void> _pickImage() async {
    setState(() {
      _isPickingImage = true;
      _imageError = null;
    });
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _imageError = 'Could not select image: $error');
      }
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required.';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.item == null && _selectedImage == null) {
      setState(() => _imageError = 'Choose an image for this listing.');
      return;
    }

    Navigator.pop(
      context,
      MarketItemDraft(
        title: _titleController.text.trim(),
        category: _category,
        listingType: _listingType,
        price: _priceController.text.trim(),
        location: _locationController.text.trim(),
        image: _selectedImage,
      ),
    );
  }
}
