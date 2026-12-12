import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/constant/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/local_db_service.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/responsive_content.dart';

class _ActivityNotification {
  const _ActivityNotification({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestampText,
    required this.icon,
    required this.targetRoute,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestampText;
  final IconData icon;
  final String targetRoute;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _readIds = <String>{};
  List<_ActivityNotification> _scanItems = <_ActivityNotification>[];
  bool _loadingScans = true;

  @override
  void initState() {
    super.initState();
    _loadScanNotifications();
  }

  Future<void> _loadScanNotifications() async {
    setState(() => _loadingScans = true);
    try {
      final rows = await LocalDbService.instance.getRecentScans(limit: 10);
      final parsed = <_ActivityNotification>[];
      for (final row in rows) {
        final id = row['id'];
        final disease = row['disease'];
        final confidence = row['confidence'];
        final createdAt = row['created_at'];
        if (disease is! String || confidence is! num) continue;
        final pct = (confidence <= 1.0 ? confidence * 100 : confidence)
            .toStringAsFixed(1);
        parsed.add(
          _ActivityNotification(
            id: 'scan_${id ?? createdAt ?? disease}',
            title: 'Leaf Scan: $disease',
            subtitle: 'Confidence $pct% recorded in local scan history',
            timestampText: createdAt is String
                ? createdAt.split('T').first
                : '',
            icon: Icons.eco_outlined,
            targetRoute: AppRoutes.plantDisease,
          ),
        );
      }
      if (mounted) {
        setState(() => _scanItems = parsed);
      }
    } finally {
      if (mounted) {
        setState(() => _loadingScans = false);
      }
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _communityStream() {
    return FirebaseFirestore.instance
        .collection('community_posts')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();
  }

  String _formatTimestamp(DateTime timestamp) {
    final elapsed = DateTime.now().difference(timestamp);
    if (elapsed.inDays > 0) {
      final month = timestamp.month.toString().padLeft(2, '0');
      final day = timestamp.day.toString().padLeft(2, '0');
      return '${timestamp.year}-$month-$day';
    }
    if (elapsed.inHours > 0) return '${elapsed.inHours}h ago';
    if (elapsed.inMinutes > 0) return '${elapsed.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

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
          'Notifications',
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 920,
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _communityStream(),
            builder: (context, snapshot) {
              final combined = <_ActivityNotification>[..._scanItems];

              if (snapshot.hasData) {
                for (final doc in snapshot.data!.docs) {
                  final data = doc.data();
                  final title = data['title'];
                  final author = data['authorName'];
                  final authorId = data['authorId'];
                  final createdAt = data['createdAt'];
                  if (title is! String || title.trim().isEmpty) continue;
                  final isOwn =
                      currentUserId != null && authorId == currentUserId;
                  combined.add(
                    _ActivityNotification(
                      id: 'post_${doc.id}',
                      title: isOwn ? 'Your post: $title' : 'Community: $title',
                      subtitle: author is String && author.isNotEmpty
                          ? 'Posted by $author'
                          : 'Farmer Community discussion',
                      timestampText: createdAt is Timestamp
                          ? _formatTimestamp(createdAt.toDate())
                          : '',
                      icon: Icons.forum_outlined,
                      targetRoute: AppRoutes.community,
                    ),
                  );
                }
              }

              if (_loadingScans && combined.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (combined.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_none_outlined,
                          size: 44,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          snapshot.hasError
                              ? 'Could not load live notifications.'
                              : 'No notifications yet.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _loadScanNotifications,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: combined.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = combined[index];
                    final isRead = _readIds.contains(item.id);

                    return Material(
                      color: isRead ? Colors.white : const Color(0xFFF9FCF9),
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.icon,
                            color: AppColors.primaryAppColor,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                            color: AppColors.primaryTextColor,
                          ),
                        ),
                        subtitle: Text(
                          item.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: item.timestampText.isEmpty
                            ? null
                            : Text(
                                item.timestampText,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                        onTap: () {
                          setState(() => _readIds.add(item.id));
                          Navigator.pushNamed(context, item.targetRoute);
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 0),
    );
  }
}
