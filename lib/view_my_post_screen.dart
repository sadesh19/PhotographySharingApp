import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'post_options_modal.dart';
import 'services/engagement_service.dart';
import 'widgets/comment_modal.dart';

class ViewMyPostScreen extends StatefulWidget {
  final String postId;
  final String imageUrl;
  final String userName;
  final String displayName;

  const ViewMyPostScreen({
    super.key,
    required this.postId,
    required this.imageUrl,
    required this.userName,
    required this.displayName,
  });

  @override
  State<ViewMyPostScreen> createState() => _ViewMyPostScreenState();
}

class _ViewMyPostScreenState extends State<ViewMyPostScreen> {
  late String _currentCaption;
  final EngagementService _engagementService = EngagementService();
  bool _isLiked = false;
  bool _isReshared = false;

  @override
  void initState() {
    super.initState();
    _currentCaption = "Caption: Loading...";
    _fetchCaption();
    _loadEngagementStatus();
  }

  Future<void> _loadEngagementStatus() async {
    final liked = await _engagementService.hasLiked(widget.postId);
    final reshared = await _engagementService.hasReshared(widget.postId);

    if (mounted) {
      setState(() {
        _isLiked = liked;
        _isReshared = reshared;
      });
    }
  }

  Future<void> _handleLike() async {
    setState(() => _isLiked = !_isLiked);

    try {
      await _engagementService.toggleLike(widget.postId);
    } catch (e) {
      setState(() => _isLiked = !_isLiked);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _handleReshare() async {
    setState(() => _isReshared = !_isReshared);

    try {
      await _engagementService.toggleReshare(widget.postId);
    } catch (e) {
      setState(() => _isReshared = !_isReshared);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _handleComment() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentModal(postId: widget.postId),
    );
  }

  void _fetchCaption() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _currentCaption = doc.data()?['caption'] ?? "No caption";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentCaption = "No caption";
        });
      }
    }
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
    const Color brandRed = Color(0xFFB70D0D);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: brandRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Your Photos',
          style: TextStyle(
              color: brandRed, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Image
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Hero(
                tag: widget.imageUrl,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.0),
                  child: Image.network(
                    widget.imageUrl,
                    height: 400,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // 2. Stats & Options
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: StreamBuilder<DocumentSnapshot>(
                stream:
                    _engagementService.getPostEngagementStream(widget.postId),
                builder: (context, snapshot) {
                  final data = snapshot.data?.data() as Map<String, dynamic>?;
                  final likesCount = data?['likesCount'] ?? 0;
                  final commentsCount = data?['commentsCount'] ?? 0;
                  final resharesCount = data?['resharesCount'] ?? 0;

                  return Row(
                    children: [
                      _buildStatItem(
                        _isLiked ? Icons.favorite : Icons.favorite_border,
                        _formatCount(likesCount),
                        onTap: _handleLike,
                        isActive: _isLiked,
                      ),
                      const SizedBox(width: 15),
                      _buildStatItem(
                        Icons.chat_bubble_outline,
                        _formatCount(commentsCount),
                        onTap: _handleComment,
                      ),
                      const SizedBox(width: 15),
                      _buildStatItem(
                        Icons.repeat,
                        _formatCount(resharesCount),
                        onTap: _handleReshare,
                        isActive: _isReshared,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.more_vert, color: Colors.black),
                        onPressed: _showPostOptions,
                      ),
                    ],
                  );
                },
              ),
            ),

            _buildCaptionSection(brandRed),

            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text("Other Photos",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: brandRed)),
            ),
            _buildOtherPhotosGrid(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showPostOptions() async {
    final String? updatedCaption = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) => PostOptionsModal(
        postId: widget.postId,
        currentCaption: _currentCaption,
        imageUrl: widget.imageUrl,
        userName: widget.userName,
      ),
    );

    if (updatedCaption != null && mounted) {
      setState(() {
        _currentCaption = updatedCaption;
      });
    }
  }

  Widget _buildStatItem(
    IconData icon,
    String count, {
    VoidCallback? onTap,
    bool isActive = false,
  }) {
    const Color brandRed = Color(0xFFB70D0D);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: isActive ? brandRed : Colors.black87,
          ),
          Text(
            count,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isActive ? brandRed : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptionSection(Color brandRed) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          CircleAvatar(radius: 12, backgroundColor: brandRed),
          const SizedBox(width: 8),
          Text(widget.userName.toLowerCase(),
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: brandRed, fontSize: 12)),
          const SizedBox(width: 5),
          Expanded(
              child: Text(
            _currentCaption,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          )),
        ],
      ),
    );
  }

  Widget _buildOtherPhotosGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .limit(10)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs
              .where((doc) => doc.id != widget.postId)
              .take(6)
              .toList();

          if (docs.isEmpty) {
            return const Text("No other photos available.",
                style: TextStyle(color: Colors.grey));
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String imageUrl = data['imageUrl'] ?? "";
              final String userName = data['userName'] ?? "User";
              final String displayName = data['displayName'] ?? "User";
              final String postId = docs[index].id;

              return GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ViewMyPostScreen(
                        postId: postId,
                        imageUrl: imageUrl,
                        userName: userName,
                        displayName: displayName,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(imageUrl, fit: BoxFit.cover),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
