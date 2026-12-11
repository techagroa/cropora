import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class MarketService {
  MarketService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  static const int _maxImageBytes = 768 * 1024;
  static const int _maxImageDimension = 1024;
  static const int _minImageDimension = 256;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection('market_items');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchItems() =>
      _items.snapshots();

  Future<void> saveItem({
    String? id,
    required String title,
    required String category,
    required String listingType,
    required String price,
    required String location,
    required XFile? image,
    String sellerRole = 'Seller',
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before managing market listings.');
    }

    final document = id == null ? _items.doc() : _items.doc(id);
    final existingData = id == null
        ? null
        : await _getOwnedItem(document, user.uid);
    final existingImageData = existingData?['imageBytes'];
    if (image == null && existingImageData is! Blob) {
      throw StateError('Choose an image for this listing.');
    }

    final imageBytes = image == null
        ? (existingImageData as Blob).bytes
        : _compressImage(await image.readAsBytes());

    await document.set({
      'title': title,
      'category': category,
      'listingType': listingType,
      'sellerRole': sellerRole,
      'price': price,
      'location': location,
      'ownerId': user.uid,
      'imageBytes': Blob(imageBytes),
      'updatedAt': FieldValue.serverTimestamp(),
      if (id == null) 'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: id != null));
  }

  Future<void> deleteItem(String id) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before managing market listings.');
    }

    final document = _items.doc(id);
    await _getOwnedItem(document, user.uid);
    await document.delete();
  }

  Uint8List _compressImage(Uint8List sourceBytes) {
    final decodedImage = img.decodeImage(sourceBytes);
    if (decodedImage == null) {
      throw StateError('The selected file is not a supported image.');
    }

    var image = _resizeToFit(decodedImage, _maxImageDimension);
    const qualityLevels = [85, 75, 65, 55, 45, 35];

    while (true) {
      for (final quality in qualityLevels) {
        final compressed = Uint8List.fromList(
          img.encodeJpg(image, quality: quality),
        );
        if (compressed.length <= _maxImageBytes) return compressed;
      }

      final longestSide = max(image.width, image.height);
      if (longestSide <= _minImageDimension) {
        throw StateError(
          'The image could not be compressed below '
          '${_maxImageBytes ~/ 1024} KB for Firestore.',
        );
      }

      image = img.copyResize(
        image,
        width: max(1, (image.width * 0.75).round()),
        height: max(1, (image.height * 0.75).round()),
      );
    }
  }

  img.Image _resizeToFit(img.Image image, int maxDimension) {
    final longestSide = max(image.width, image.height);
    if (longestSide <= maxDimension) return image;

    final scale = maxDimension / longestSide;
    return img.copyResize(
      image,
      width: (image.width * scale).round(),
      height: (image.height * scale).round(),
    );
  }

  Future<Map<String, dynamic>> _getOwnedItem(
    DocumentReference<Map<String, dynamic>> document,
    String uid,
  ) async {
    final snapshot = await document.get();
    final data = snapshot.data();
    if (data == null) {
      throw StateError('This market listing no longer exists.');
    }
    if (data['ownerId'] != uid) {
      throw StateError('You can only manage your own market listings.');
    }
    return data;
  }
}
