import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/engagement_service.dart';
import 'widgets/comment_modal.dart';

class SinglePostView extends StatefulWidget {
          }

class _SinglePostViewState extends State<SinglePostView> {
  final Color brandRed = const Color(0xFFC62828);
  final EngagementService _engagementService = EngagementService();

  bool _isLiked = false;
  bool _isReshared = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEngagementStatus();
  }

  Future<void> _loadEngagementStatus() async {
    if (widget.postId != null) {
      final collection = widget.isDemo ? 'demo_posts' : 'posts';
      final liked = await _engagementService.hasLiked(widget.postId!,
          collectionName: collection);
      final reshared = await _engagementService.hasReshared(widget.postId!,
          collectionName: collection);

      if (mounted) {
        setState(() {
          _isLiked = liked;
          _isReshared = reshared;
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLike() async {
    if (widget.postId == null) return;

    setState(() => _isLiked = !_isLiked);

    try {
      final collection = widget.isDemo ? 'demo_posts' : 'posts';
      await _engagementService.toggleLike(widget.postId!,
          collectionName: collection);
    } catch (e) {
      // Revert on error
      setState(() => _isLiked = !_isLiked);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _handleReshare() async {
    if (widget.postId == null) return;

    setState(() => _isReshared = !_isReshared);

    try {
      final collection = widget.isDemo ? 'demo_posts' : 'posts';
      await _engagementService.toggleReshare(widget.postId!,
          collectionName: collection);
    } catch (e) {
      // Revert on error
      setState(() => _isReshared = !_isReshared);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _handleComment() {
    if (widget.postId == null) return;

    final collection = widget.isDemo ? 'demo_posts' : 'posts';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentModal(
        postId: widget.postId!,
        collectionName: collection,
      ),
    );
  }

  String _getRelevantSuggestionUrl(int index) {
    return '${widget.passedImageUrl.split('/400')[0]}_suggest_$index/400/400';
  }

  // Format count to display with 'k' for thousands
  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              _buildMainImage(),
              _buildPostDetails(),
              _buildSuggestionsGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: IconButton(
        icon: Icon(Icons.arrow_back, color: brandRed, size: 28),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildMainImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Hero(
        tag: widget.passedImageUrl,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1,
            child: Image.network(
              widget.passedImageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostDetails() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Engagement Section with Icons ---
          if (widget.postId != null)
            StreamBuilder<DocumentSnapshot>(
              stream: _engagementService.getPostEngagementStream(
                widget.postId!,
                collectionName: widget.isDemo ? 'demo_posts' : 'posts',
              ),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;
                final likesCount = data?['likesCount'] ?? widget.likes;
                final commentsCount = data?['commentsCount'] ?? widget.comments;
                final resharesCount = data?['resharesCount'] ?? widget.reposts;

                return Row(
                  children: [
                    _buildEngagementItem(
                      _isLiked ? Icons.favorite : Icons.favorite_border,
                      _formatCount(likesCount),
                      onTap: _handleLike,
                      isActive: _isLiked,
                    ),
                    const SizedBox(width: 25),
                    _buildEngagementItem(
                      Icons.chat_bubble_outline,
                      _formatCount(commentsCount),
                      onTap: _handleComment,
                    ),
                    const SizedBox(width: 25),
                    _buildEngagementItem(
                      Icons.repeat,
                      _formatCount(resharesCount),
                      onTap: _handleReshare,
                      isActive: _isReshared,
                    ),
                  ],
                );
              },
            )
          else
            Row(
              children: [
                _buildEngagementItem(
                  Icons.favorite_border,
                  _formatCount(widget.likes),
                  onTap: _handleLike,
                ),
                const SizedBox(width: 25),
                _buildEngagementItem(
                  Icons.chat_bubble_outline,
                  _formatCount(widget.comments),
                  onTap: _handleComment,
                ),
                const SizedBox(width: 25),
                _buildEngagementItem(
                  Icons.repeat,
                  _formatCount(widget.reposts),
                  onTap: _handleReshare,
                ),
              ],
            ),
          const SizedBox(height: 16),

          // User Info and Caption - Fetch from Firestore
          if (widget.postId != null)
            StreamBuilder<DocumentSnapshot>(
              stream: _engagementService.getPostEngagementStream(
                widget.postId!,
                collectionName: widget.isDemo ? 'demo_posts' : 'posts',
              ),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;
                final userName = data?['userName'] ?? 'user';
                final displayName = data?['displayName'] ?? 'User';
                final caption = data?['caption'] ?? '';

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(radius: 12, backgroundColor: brandRed),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              color: Colors.black, fontSize: 13),
                          children: [
                            TextSpan(
                              text: "$userName  ",
                              style: TextStyle(
                                  color: brandRed, fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: caption),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 12, backgroundColor: brandRed),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black, fontSize: 13),
                      children: [
                        TextSpan(
                          text: "user  ",
                          style: TextStyle(
                              color: brandRed, fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(text: "No caption"),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Helper to build Icon + Number column
  Widget _buildEngagementItem(
    IconData icon,
    String count, {
    VoidCallback? onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            color: isActive ? brandRed : Colors.black87,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? brandRed : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Suggestions",
            style: TextStyle(
                color: brandRed, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final String suggestionUrl = _getRelevantSuggestionUrl(index);
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  suggestionUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(color: Colors.grey[100]);
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
