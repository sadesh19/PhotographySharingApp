import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';
import 'go_to_settings_screen.dart';
import 'view_my_post_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'create_post_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color _primaryRed = const Color(0xFFB70D0D);

  // --- STATE VARIABLES ---
  String _userName = "Loading...";
  String _displayName = "Loading...";

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          final data = doc.data();
          if (mounted && data != null) {
            setState(() {
              _displayName = data['name'] ?? "No Name";
              _userName =
                  data['username'] ?? data['email']?.split('@')[0] ?? "User";
            });
          }
        }
      } catch (e) {
        debugPrint("Error fetching profile: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildTopBar(),
                  const SizedBox(height: 20),

                  // --- PROFILE HEADER ---
                  Center(
                    child: Column(
                      children: [
                        Text(
                          _displayName,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB70D0D),
                          ),
                        ),
                        Text(
                          "@$_userName",
                          style:
                              TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    "Your Photos",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB70D0D),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- PHOTO GRID ---
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      // Filter posts by current user's userId (No orderBy = No Index needed)
                      stream: FirebaseFirestore.instance
                          .collection('posts')
                          .where('userId',
                              isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          print('Profile error: ${snapshot.error}');
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('Error loading photos'),
                                Text(
                                  '${snapshot.error}',
                                  style: const TextStyle(fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        }
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text("You haven't uploaded any photos yet."),
                          );
                        }

                        // Create a local list and sort it by timestamp (descending order)
                        final posts = snapshot.data!.docs;
                        posts.sort((a, b) {
                          Timestamp t1 = a['createdAt'] ?? Timestamp.now();
                          Timestamp t2 = b['createdAt'] ?? Timestamp.now();
                          return t2.compareTo(t1); // Newest first
                        });

                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 120),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            final postData =
                                posts[index].data() as Map<String, dynamic>;
                            final String postId = posts[index].id;
                            final String imageUrl = postData['imageUrl'] ?? "";

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ViewMyPostScreen(
                                      postId: postId,
                                      imageUrl: imageUrl,
                                      userName: _userName,
                                      displayName: _displayName,
                                    ),
                                  ),
                                );
                              },
                              child: Hero(
                                tag: imageUrl,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error,
                                            stackTrace) =>
                                        Container(
                                            color: Colors.grey[200],
                                            child:
                                                const Icon(Icons.broken_image)),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // --- FLOATING NAV BAR ---
            _buildFloatingNavBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(
                  currentName: _displayName,
                  currentUserName: _userName,
                ),
              ),
            );

            if (result != null && result is Map) {
              setState(() {
                _userName = result['userName'] ?? _userName;
                _displayName = result['name'] ?? _displayName;
              });
            }
          },
          behavior: HitTestBehavior.opaque,
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF800000), // Maroon color
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const Text(
                "Profile",
                style: TextStyle(
                  color: Color(0xFFB70D0D),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false,
              pageBuilder: (context, _, __) => const GoToSettingsScreen(),
            ),
          ),
          icon: const Icon(Icons.more_vert, size: 28),
        ),
      ],
    );
  }

  Widget _buildFloatingNavBar() {
    return Positioned(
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
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, Icons.home_outlined, "Home"),
            _buildNavItem(1, Icons.notifications_outlined, "Notif",
                badgeCount: 2),
            _buildNavItem(2, Icons.photo_library_outlined, "Photos"),
            _buildNavItem(3, Icons.person, "Profile", isActive: true),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label,
      {bool isActive = false, int? badgeCount}) {
    return GestureDetector(
      onTap: () {
        if (isActive) return;

        if (index == 0) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, anim1, anim2) => const HomeScreen(),
              transitionDuration: Duration.zero,
              settings: const RouteSettings(name: '/home'),
            ),
          );
        } else if (index == 1) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationsScreen()));
        } else if (index == 2) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CreatePostScreen()));
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon,
                  color: isActive ? _primaryRed : Colors.black, size: 28),
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Colors.black, shape: BoxShape.circle),
                    child: Text(
                      badgeCount.toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          Text(label,
              style: TextStyle(
                  color: isActive ? _primaryRed : Colors.black, fontSize: 12)),
        ],
      ),
    );
  }
}
