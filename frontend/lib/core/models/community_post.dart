import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityReply {
  const CommunityReply({
    required this.authorId,
    required this.authorName,
    required this.text,
  });

  final String authorId;
  final String authorName;
  final String text;

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'authorName': authorName,
    'text': text,
  };

  factory CommunityReply.fromMap(Map<String, dynamic> map) {
    final authorId = map['authorId'];
    final authorName = map['authorName'];
    final text = map['text'];
    if (authorId is! String ||
        authorId.trim().isEmpty ||
        authorName is! String ||
        authorName.trim().isEmpty ||
        text is! String ||
        text.trim().isEmpty) {
      throw const FormatException('Community reply is missing required fields.');
    }
    return CommunityReply(
      authorId: authorId,
      authorName: authorName,
      text: text,
    );
  }
}

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.category,
    required this.title,
    required this.body,
    required this.replies,
    this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String category;
  final String title;
  final String body;
  final List<CommunityReply> replies;
  final DateTime? createdAt;

  String get avatarLetter {
    final trimmed = authorName.trim();
    return trimmed.isEmpty ? 'F' : trimmed[0].toUpperCase();
  }

  String get replyLabel =>
      replies.length == 1 ? '1 reply' : '${replies.length} replies';

  String get timeAgo {
    final date = createdAt;
    if (date == null) return 'Just now';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  factory CommunityPost.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    String requiredString(String key) {
      final value = data[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Community post is missing a valid "$key".');
      }
      return value;
    }

    final rawReplies = data['replies'];
    final parsedReplies = <CommunityReply>[];
    if (rawReplies is List) {
      for (final entry in rawReplies) {
        if (entry is Map<String, dynamic>) {
          parsedReplies.add(CommunityReply.fromMap(entry));
        }
      }
    }

    final timestamp = data['createdAt'];
    final createdAt = timestamp is Timestamp ? timestamp.toDate() : null;

    return CommunityPost(
      id: document.id,
      authorId: requiredString('authorId'),
      authorName: requiredString('authorName'),
      category: requiredString('category'),
      title: requiredString('title'),
      body: requiredString('body'),
      replies: parsedReplies,
      createdAt: createdAt,
    );
  }
}