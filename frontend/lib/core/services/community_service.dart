import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/community_post.dart';
import '../utils/user_display_name.dart';

class CommunityService {
  CommunityService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('community_posts');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchPosts() =>
      _posts.orderBy('createdAt', descending: true).snapshots();

  String _currentAuthorName(User user) => userDisplayName(
    isAuthenticated: true,
    displayName: user.displayName,
    email: user.email,
  );

  Future<void> createPost({
    required String category,
    required String title,
    required String body,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before posting to the community.');
    }

    await _posts.doc().set({
      'authorId': user.uid,
      'authorName': _currentAuthorName(user),
      'category': category,
      'title': title,
      'body': body,
      'replies': <Map<String, dynamic>>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addReply({
    required String postId,
    required String text,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before replying to a discussion.');
    }

    final reply = CommunityReply(
      authorId: user.uid,
      authorName: _currentAuthorName(user),
      text: text,
    );

    await _posts.doc(postId).update({
      'replies': FieldValue.arrayUnion([reply.toMap()]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before managing community posts.');
    }

    final document = _posts.doc(postId);
    final snapshot = await document.get();
    final data = snapshot.data();
    if (data == null) {
      throw StateError('This discussion post no longer exists.');
    }
    if (data['authorId'] != user.uid) {
      throw StateError('You can only delete your own posts.');
    }

    await document.delete();
  }
}