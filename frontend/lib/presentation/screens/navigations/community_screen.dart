import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/models/community_post.dart';
import '../../../core/services/community_service.dart';
import '../../../widgets/bottom_navigation.dart';
import '../../../widgets/responsive_content.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final CommunityService _communityService = CommunityService();
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All',
    'Paddy',
    'Vegetables',
    'Machinery',
    'Markets',
  ];

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _postsStream;
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _postsStream = _communityService.watchPosts();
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
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 1180,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isSaving) const LinearProgressIndicator(),

                  // Header Title & Subtitle
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Farmer Community',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryTextColor,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Learn, share and discuss with fellow farmers',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEFEF),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.green.shade100,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(
                          () => _searchQuery = value.trim().toLowerCase(),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search discussions...',
                          hintStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 20,
                          ),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.grey,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 32,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category Chips
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final isSelected = _selectedCategoryIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              _categories[index],
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade700,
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

                  // Status Pill
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.wifi, size: 14, color: Color(0xFF2E7D32)),
                          SizedBox(width: 6),
                          Text(
                            'Community updates appear in real time',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Live Firestore Discussion List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _postsStream,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return _buildMessage(
                            'Could not load discussions: ${snapshot.error}',
                            icon: Icons.error_outline,
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final posts = <CommunityPost>[];
                        final invalidPosts = <String>[];
                        final selectedCategory =
                            _categories[_selectedCategoryIndex];

                        for (final document in snapshot.data!.docs) {
                          try {
                            final post = CommunityPost.fromDocument(document);
                            final matchesCategory =
                                selectedCategory == 'All' ||
                                post.category == selectedCategory;
                            final searchText =
                                '${post.title} ${post.body} ${post.authorName} ${post.category}'
                                    .toLowerCase();
                            if (matchesCategory &&
                                searchText.contains(_searchQuery)) {
                              posts.add(post);
                            }
                          } on FormatException catch (error) {
                            invalidPosts.add(
                              '${document.id}: ${error.message}',
                            );
                          }
                        }

                        if (posts.isEmpty && invalidPosts.isEmpty) {
                          return _buildMessage(
                            snapshot.data!.docs.isEmpty
                                ? 'No discussions yet. Tap + to start one.'
                                : 'No discussions match your search.',
                            icon: Icons.forum_outlined,
                          );
                        }

                        final currentUserId =
                            FirebaseAuth.instance.currentUser?.uid;

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 84),
                          children: [
                            for (final post in posts) ...[
                              _buildCommunityPostCard(
                                post,
                                isOwner: post.authorId == currentUserId,
                              ),
                              const SizedBox(height: 12),
                            ],
                            for (final error in invalidPosts)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildMessage(
                                  'Could not display post $error',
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

              // Floating Action Button (Fixed)
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  onPressed: _isSaving ? null : _showCreatePostDialog,
                  backgroundColor: AppColors.primaryAppColor,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 3),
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

  Widget _buildCommunityPostCard(CommunityPost post, {required bool isOwner}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openPostThread(post),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryAppColor,
                  child: Text(
                    post.avatarLetter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  post.authorName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTextColor,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    post.category,
                    style: const TextStyle(
                      color: Color(0xFF2E7D32),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  post.timeAgo,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                if (isOwner)
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (action) {
                      if (action == 'delete') _confirmDelete(post);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete post'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              post.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              post.body,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 14,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  post.replyLabel,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreatePostDialog() async {
    if (_isSaving) return;
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String category = _selectedCategoryIndex == 0
        ? 'Paddy'
        : _categories[_selectedCategoryIndex];

    final draft =
        await showDialog<({String category, String title, String body})>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('New discussion'),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            for (final c in _categories.where(
                              (c) => c != 'All',
                            ))
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => category = val);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: titleController,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: bodyController,
                          maxLines: 4,
                          maxLength: 1000,
                          decoration: const InputDecoration(
                            labelText: 'Details',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null,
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
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.pop(context, (
                      category: category,
                      title: titleController.text.trim(),
                      body: bodyController.text.trim(),
                    ));
                  },
                  child: const Text('Publish'),
                ),
              ],
            ),
          ),
        );

    titleController.dispose();
    bodyController.dispose();

    if (draft == null || !mounted) return;
    setState(() => _isSaving = true);
    try {
      await _communityService.createPost(
        category: draft.category,
        title: draft.title,
        body: draft.body,
      );
      if (mounted) {
        _showMessage('Discussion published.', icon: Icons.check_circle_outline);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          'Could not publish post: $error',
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openPostThread(CommunityPost post) async {
    final replyController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.72,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${post.authorName} • ${post.category} • ${post.timeAgo}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(post.body, style: const TextStyle(fontSize: 13)),
                    const Divider(height: 20),
                    Expanded(
                      child: post.replies.isEmpty
                          ? const Center(
                              child: Text(
                                'No replies yet.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: post.replies.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, idx) {
                                final r = post.replies[idx];
                                return Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F7F4),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.authorName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        r.text,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: replyController,
                            decoration: const InputDecoration(
                              hintText: 'Write a reply...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryAppColor,
                          ),
                          icon: const Icon(Icons.send, color: Colors.white),
                          onPressed: () async {
                            final text = replyController.text.trim();
                            if (text.isEmpty) return;
                            try {
                              await _communityService.addReply(
                                postId: post.id,
                                text: text,
                              );
                              replyController.clear();
                              if (context.mounted) Navigator.pop(sheetContext);
                              if (mounted) {
                                _showMessage(
                                  'Reply posted.',
                                  icon: Icons.check_circle_outline,
                                );
                              }
                            } catch (error) {
                              if (mounted) {
                                _showMessage(
                                  'Could not post reply: $error',
                                  icon: Icons.error_outline,
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    replyController.dispose();
  }

  Future<void> _confirmDelete(CommunityPost post) async {
    if (_isSaving) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete post?'),
        content: Text('Delete "${post.title}"?'),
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
      await _communityService.deletePost(post.id);
      if (mounted) {
        _showMessage('Post deleted.', icon: Icons.check_circle_outline);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          'Could not delete post: $error',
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
