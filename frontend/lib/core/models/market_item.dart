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
    this.status = 'active',
    this.completedBy,
    this.counterpartyCompletionId,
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
  final String status;
  final String? completedBy;
  final String? counterpartyCompletionId;

  bool get isRental => listingType.toLowerCase() == 'for rent';
  bool get isCompleted => status == 'completed';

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
    final rawStatus = data['status'];
    if (rawStatus != null &&
        (rawStatus is! String ||
            (rawStatus != 'active' && rawStatus != 'completed'))) {
      throw const FormatException('Market listing has an invalid status.');
    }
    final rawCompletedBy = data['completedBy'];
    if (rawCompletedBy != null &&
        (rawCompletedBy is! String || rawCompletedBy.trim().isEmpty)) {
      throw const FormatException(
        'Market listing has an invalid completion owner.',
      );
    }
    if (rawStatus == 'completed' && rawCompletedBy == null) {
      throw const FormatException(
        'Completed market listing is missing its completion owner.',
      );
    }
    final rawCounterpartyCompletionId = data['counterpartyCompletionId'];
    if (rawCounterpartyCompletionId != null &&
        (rawCounterpartyCompletionId is! String ||
            rawCounterpartyCompletionId.trim().isEmpty)) {
      throw const FormatException(
        'Market listing has an invalid counterparty completion.',
      );
    }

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
      status: rawStatus is String ? rawStatus : 'active',
      completedBy: rawCompletedBy is String ? rawCompletedBy : null,
      counterpartyCompletionId: rawCounterpartyCompletionId is String
          ? rawCounterpartyCompletionId
          : null,
    );
  }
}
