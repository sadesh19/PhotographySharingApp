import 'package:flutter/material.dart';
import 'single_post_view.dart';
import 'search_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'create_post_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  final String? searchQuery;
  const HomeScreen({super.key, this.searchQuery});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color _primaryRed = const Color(0xFFB70D0D);
  final Color _inactiveGray = const Color(0xFF777777);
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            CustomScrollView(
              // BouncingScrollPhysics gives that nice iOS-style elastic feel
              physics: const BouncingScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Search Bar Section
                SliverToBoxAdapter(child: _buildSearchBar()),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // --- CONDITIONAL CONTENT ---
                if (widget.searchQuery != null) ...[
                  // Search Results Mode
                  _buildSectionHeader("Results for \"${widget.searchQuery}\""),
                  _buildImageGrid(
                      30, "search_results"), // Show more items for search
                ] else ...[
                  // Default Home Mode
                  // Section 1: Featured Photos (1 screen)
                  _buildSectionHeader("Featured Photos"),
                  _buildImageGrid(18, "featured"),

                  // Section 2: Trending Posts (1 screen)
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                  _buildSectionHeader("Trending Posts"),
                  _buildImageGrid(18, "trending"),

                  // Section 3: New For You (1 screen)
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                  _buildSectionHeader("New For You"),
                  _buildImageGrid(18, "newforyou"),
                ],

                // Padding at the bottom so content isn't hidden by the Floating Nav Bar
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),

            // The Floating Navigation Bar
            _buildFloatingNavBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        if (widget.searchQuery == null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const SearchScreen()));
        } else {
          // If already searching, clicking might edit the search?
          // For now, let's Pop to go back to search or go to search again.
          Navigator.pop(context); // Acts as a back button
        }
      },
      child: Center(
        child: Container(
          height: 50,
          width: MediaQuery.of(context).size.width * 0.90,
          decoration: BoxDecoration(
            color: _primaryRed,
            borderRadius: BorderRadius.circular(30),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 16.0), // Adjusted padding
          child: Row(
            children: [
              if (widget.searchQuery != null)
                const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.arrow_back, color: Colors.white),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(right: 12.0), // Original spacing
                  child: Icon(Icons.search,
                      color: Colors.white, size: 24), // Added explicit size
                ),
              Expanded(
                child: Text(
                  widget.searchQuery ?? "Search....",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.searchQuery != null)
                const Icon(Icons.close, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Text(
          title,
          style: TextStyle(
              color: _primaryRed, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildImageGrid(int count, String sectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('posts').snapshots(),
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SliverToBoxAdapter(
            child: Container(
              height: 200,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(),
            ),
          );
        }

        // Handle error state
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Container(
              height: 200,
              alignment: Alignment.center,
              child: Text('Error loading posts: ${snapshot.error}'),
            ),
          );
        }

        // Handle empty state
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Container(
              height: 200,
              alignment: Alignment.center,
              child: const Text(
                'No posts yet. Be the first to share!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          );
        }

        // Get posts and sort locally by createdAt (newest first)
        final allPosts = snapshot.data!.docs;
        allPosts.sort((a, b) {
          Timestamp t1 = a['createdAt'] ?? Timestamp.now();
          Timestamp t2 = b['createdAt'] ?? Timestamp.now();
          return t2.compareTo(t1); // Newest first
        });

        // Limit the number of posts shown based on count parameter
        final posts = allPosts.take(count).toList();

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
              childAspectRatio: 1.0,
            ),
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final postDoc = posts[index];
                final postData = postDoc.data() as Map<String, dynamic>;
                final String imageUrl = postData['imageUrl'] ?? '';
                final String postId = postDoc.id;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SinglePostView(
                          passedImageUrl: imageUrl,
                          likes: postData['likesCount'] ?? 0,
                          comments: postData['commentsCount'] ?? 0,
                          reposts: postData['resharesCount'] ?? 0,
                          postId: postId,
                          isDemo: false, // Real post from posts collection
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
                        // Loading placeholder for smoother scrolling
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.grey),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: posts.length,
            ),
          ),
        );
      },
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
                offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, Icons.home_filled, "Home", showTriangle: true),
            _buildNavItem(1, Icons.notifications_none, "Notif", badgeCount: 2),
            _buildNavItem(2, Icons.photo_library_outlined, "Photos"),
            _buildNavItem(3, Icons.person_outline, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label,
      {bool showTriangle = false, int? badgeCount}) {
    final bool isSelected = _selectedIndex == index;
    final Color color = isSelected ? _primaryRed : _inactiveGray;

    return GestureDetector(
      onTap: () {
        if (index == _selectedIndex) return;

        setState(() {
          _selectedIndex = index;
        });

        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const NotificationsScreen()));
            break;
          case 2:
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const CreatePostScreen()));
            break;
          case 3:
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, anim1, anim2) => const ProfileScreen(),
                transitionDuration: Duration.zero,
                settings: const RouteSettings(name: '/profile'),
              ),
            );
            break;
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showTriangle && isSelected)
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
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Colors.black, shape: BoxShape.circle),
                    child: Text('$badgeCount',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
