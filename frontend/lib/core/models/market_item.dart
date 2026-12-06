import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

class MarketItem {
  const MarketItem({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.location,
    required this.ownerId,
    required this.imageBytes,
  });

  final String id;
  final String title;
  final String category;
  final String price;
  final String location;
  final String ownerId;
  final Uint8List imageBytes;

  factory MarketItem.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    String requiredString(String key) {
      final value = data[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Market listing is missing a valid "$key".');
      }
      return value;
    }

    final imageData = data['imageBytes'];
    if (imageData is! Blob || imageData.bytes.isEmpty) {
      throw const FormatException('Market listing has invalid image data.');
    }

    return MarketItem(
      id: document.id,
      title: requiredString('title'),
      category: requiredString('category'),
      price: requiredString('price'),
      location: requiredString('location'),
      ownerId: requiredString('ownerId'),
      imageBytes: imageData.bytes,
    );
  }
}
