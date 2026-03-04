import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'gallery_screen.dart'; // Import the new Gallery screen
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final Color _brandRed = const Color(0xFFB70D0D);
  final Color _inactiveGray = const Color(0xFF777777);
  final TextEditingController _captionController = TextEditingController();

  // This will now hold the actual URL returned from the Gallery
  String? _selectedImageUrl;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _uploadPost() async {
    if (_selectedImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a photo first!")),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 1. Fetch user name for the post (optional, can just use Auth displayName)
      String userName = user.displayName ?? "User";
      // Try to get latest from Firestore if possible, else fallback
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        userName = userDoc.data()?['name'] ?? userName;
      }

      // 2. Save Post to Firestore
      await FirebaseFirestore.instance.collection('posts').add({
        'userId': user.uid,
        'userName': userName,
        'imageUrl': _selectedImageUrl,
        'caption': _captionController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'comments': 0,
      });

      if (mounted) {
        // Navigate to success screen
        Navigator.pushNamed(context, '/upload_success');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error uploading post: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _brandRed, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Add Photo",
          style: TextStyle(
              color: _brandRed, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. UPDATED PHOTO SELECTION AREA
                  GestureDetector(
                    onTap: () async {
                      // Navigate to Gallery and wait for the image URL
                      final String? result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const GalleryScreen()),
                      );

                      if (result != null) {
                        setState(() {
                          _selectedImageUrl = result;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 380,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E5E5),
                        borderRadius: BorderRadius.circular(16),
                        image: _selectedImageUrl != null
                            ? DecorationImage(
                                image: NetworkImage(_selectedImageUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selectedImageUrl == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt_rounded,
                                    color: _brandRed, size: 50),
                                const SizedBox(height: 16),
                                const Text(
                                  "Tap to select a photo",
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.black87),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    "Caption",
                    style: TextStyle(
                        color: _brandRed,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _captionController,
                    maxLines: 4,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: "Write a caption...",
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: _brandRed),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: _brandRed, width: 2.0),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 3. SHARE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _uploadPost, // Call the new upload function
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brandRed,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28)),
                      ),
                      child: const Text(
                        "Share Photo",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
            _buildFloatingNavBar(),
          ],
        ),
      ),
    );
  }

  // ... (Keep your _buildFloatingNavBar and _buildNavItem code exactly as it was)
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
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, Icons.home_outlined, "Home"),
            _buildNavItem(1, Icons.notifications_outlined, "Notif",
                badgeCount: 2),
            _buildNavItem(2, Icons.photo_library, "Photos", isActive: true),
            _buildNavItem(3, Icons.person_outline, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label,
      {bool isActive = false, int? badgeCount}) {
    final Color color = isActive ? _brandRed : _inactiveGray;
    return GestureDetector(
      onTap: () {
        if (isActive) return;
        if (index == 0) Navigator.pushReplacementNamed(context, '/home');
        if (index == 1)
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationsScreen()));
        if (index == 3)
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()));
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isActive)
            Icon(Icons.arrow_drop_down, color: _brandRed, size: 20)
          else
            const SizedBox(height: 20),
          Icon(icon, color: color, size: 28),
          Text(
            label,
            style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
