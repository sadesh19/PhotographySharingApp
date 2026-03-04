import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';
import 'create_post_screen.dart';
import 'profile_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Color _primaryRed = const Color(0xFFB70D0D);
  final Color _inactiveGray = const Color(0xFF777777);
  final Color _unreadBlue = const Color(0xFF5AC8FA);

  // Helper method to get relative time
  String _getRelativeTime(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';

    final now = DateTime.now();
    final time = timestamp.toDate();
    final difference = now.difference(time);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else {
      return '${time.month}/${time.day}/${time.year}';
    }
  }

  // Helper method to get action text
  String _getActionText(String type) {
    switch (type) {
      case 'like':
        return 'liked';
      case 'comment':
        return 'commented on';
      case 'reshare':
        return 'reshared';
      default:
        return 'interacted with';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      "Notifications",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Real-time notifications from Firestore
                if (currentUserId != null)
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('notifications')
                        .where('postOwnerId', isEqualTo: currentUserId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.0),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40.0),
                              child: Text(
                                  'Error loading notifications: ${snapshot.error}'),
                            ),
                          ),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.0),
                              child: Text(
                                'No notifications yet',
                                style:
                                    TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            ),
                          ),
                        );
                      }

                      // Sort notifications by createdAt (newest first)
                      final notifications = snapshot.data!.docs;
                      notifications.sort((a, b) {
                        Timestamp t1 = a['createdAt'] ?? Timestamp.now();
                        Timestamp t2 = b['createdAt'] ?? Timestamp.now();
                        return t2.compareTo(t1);
                      });

                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index == notifications.length) {
                              return const SizedBox(height: 120);
                            }

                            final notificationData = notifications[index].data()
                                as Map<String, dynamic>;
                            final type = notificationData['type'] ?? '';
                            final actorUsername =
                                notificationData['actorUsername'] ?? 'user';
                            final postImageUrl =
                                notificationData['postImageUrl'] ?? '';
                            final commentText = notificationData['commentText'];
                            final createdAt =
                                notificationData['createdAt'] as Timestamp?;
                            final isRead = notificationData['read'] ?? false;

                            // Build content widget based on type
                            Widget? contentWidget;
                            if (type == 'comment' && commentText != null) {
                              contentWidget = Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border(
                                      left: BorderSide(
                                          color: _primaryRed, width: 3)),
                                ),
                                child: Text(
                                  '"$commentText"',
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            } else if (postImageUrl.isNotEmpty) {
                              contentWidget = ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  postImageUrl,
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    height: 60,
                                    width: 60,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image),
                                  ),
                                ),
                              );
                            }

                            return _buildNotificationItem(
                              imageUrl:
                                  'https://ui-avatars.com/api/?name=$actorUsername&background=B70D0D&color=fff',
                              name: '@$actorUsername',
                              action: _getActionText(type),
                              target: 'your photo',
                              time: _getRelativeTime(createdAt),
                              content: contentWidget,
                              isRead: isRead,
                            );
                          },
                          childCount: notifications.length + 1,
                        ),
                      );
                    },
                  )
                else
                  const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Text('Please log in to see notifications'),
                      ),
                    ),
                  ),
              ],
            ),

            // --- BOTTOM NAVIGATION BAR (Floating) ---
            Positioned(
              left: 20,
              right: 20,
              bottom: 30,
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(0, Icons.home_outlined, "Home"),
                    _buildNavItem(1, Icons.notifications, "Notif",
                        isActive: true, badgeCount: 2),
                    _buildNavItem(2, Icons.photo_library_outlined, "Photos"),
                    _buildNavItem(3, Icons.person_outline, "Profile"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required String imageUrl,
    required String name,
    required String action,
    required String target,
    required String time,
    Widget? content,
    bool isRead = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with Unread Indicator
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(imageUrl),
                    ),
                  ),
                  if (!isRead)
                    Positioned(
                      left: 0,
                      top: 12,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: _unreadBlue, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontSize: 15, color: Colors.black, height: 1.3),
                        children: [
                          TextSpan(
                              text: "$name ",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB70D0D))),
                          TextSpan(
                              text: "$action ",
                              style:
                                  const TextStyle(fontWeight: FontWeight.w400)),
                          TextSpan(
                              text: target,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    if (content != null) ...[
                      const SizedBox(height: 10),
                      content
                    ],
                    const SizedBox(height: 6),
                    Text(time,
                        style:
                            TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, thickness: 0.5, color: Colors.grey[200]),
      ],
    );
  }

  // Navigation Logic stays the same
  Widget _buildNavItem(int index, IconData icon, String label,
      {bool isActive = false, int? badgeCount}) {
    final Color color = isActive ? _primaryRed : _inactiveGray;
    return GestureDetector(
      onTap: () {
        if (isActive) return;
        if (index == 0) Navigator.pushReplacementNamed(context, '/home');
        if (index == 2)
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CreatePostScreen()));
        if (index == 3)
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()));
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive)
            Icon(Icons.arrow_drop_down, color: _primaryRed, size: 20)
          else
            const SizedBox(height: 20),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 28),
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  right: -2,
                  top: -8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Colors.black, shape: BoxShape.circle),
                    child: Text(badgeCount.toString(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500)),
        ],
      ),
    );
  }
}
