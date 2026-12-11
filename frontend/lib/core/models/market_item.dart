import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

class MarketItem {
  const MarketItem({
    required this.id,
    required this.title,
    required this.category,
    required this.listingType,
    required this.price,
    required this.location,
    required this.ownerId,
    required this.imageBytes,
    this.sellerRole = 'Seller',
  });

  final String id;
  final String title;
  final String category;
  final String listingType; // 'For Sale' or 'For Rent'
  final String price;
  final String location;
  final String ownerId;
  final Uint8List imageBytes;
  final String sellerRole;

  bool get isRental => listingType.toLowerCase() == 'for rent';

  factory MarketItem.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    String requiredString(String key) {
      final value = data[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Market listing is missing a valid "$key".');
      }
      return value.trim();
    }

    final imageData = data['imageBytes'];
    if (imageData is! Blob || imageData.bytes.isEmpty) {
      throw const FormatException('Market listing has invalid image data.');
    }

    final category = requiredString('category');
    final defaultListingType =
        category == 'Machinery' || category == 'Equipment'
        ? 'For Rent'
        : 'For Sale';
    final rawListingType = data['listingType'];
    final listingType =
        (rawListingType is String && rawListingType.trim().isNotEmpty)
        ? rawListingType.trim()
        : defaultListingType;

    final rawSellerRole = data['sellerRole'];
    final sellerRole =
        (rawSellerRole is String && rawSellerRole.trim().isNotEmpty)
        ? rawSellerRole.trim()
        : 'Seller';

    return MarketItem(
      id: document.id,
      title: requiredString('title'),
      category: category,
      listingType: listingType,
      price: requiredString('price'),
      location: requiredString('location'),
      ownerId: requiredString('ownerId'),
      imageBytes: imageData.bytes,
      sellerRole: sellerRole,
    );
  }
}
