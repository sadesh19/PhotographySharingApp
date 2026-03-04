import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentUserName;

  const EditProfileScreen(
      {super.key,
      this.currentName = "Sadia",
      this.currentUserName = "Sadia5359"});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final Color _primaryRed = const Color(0xFFB70D0D);

  late TextEditingController _userNameController;
  late TextEditingController _nameController;
  final TextEditingController _ratesController =
      TextEditingController(text: "10\$/photo");
  final TextEditingController _aboutController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize with existing data passed from constructor (fallback)
    _userNameController = TextEditingController(text: widget.currentUserName);
    _nameController = TextEditingController(text: widget.currentName);

    // Fetch latest from DB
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
        if (doc.exists && mounted) {
          final data = doc.data() as Map<String, dynamic>;
          setState(() {
            _nameController.text = data['name'] ?? widget.currentName;
            _userNameController.text =
                data['username'] ?? widget.currentUserName;
            _ratesController.text = data['rates'] ?? "10\$/photo";
            _aboutController.text = data['about'] ?? "";
          });
        }
      } catch (e) {
        debugPrint("Error fetching profile: $e");
      }
    }
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _nameController.dispose();
    _ratesController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final newName = _nameController.text.trim();
    final newUserName = _userNameController.text.trim();
    final newRates = _ratesController.text.trim();
    final newAbout = _aboutController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Name cannot be empty"),
            backgroundColor: _primaryRed),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': newName,
          'username': newUserName,
          'rates': newRates,
          'about': newAbout,
          // Merge true is safer if we don't want to overwrite other fields like 'createdAt'
          // But set(..., SetOptions(merge: true)) or update() is preferred.
          // Since 'update' fails if doc doesn't exist, and we want to ensure these specific fields exist:
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile Updated!")),
          );

          // Return data to update previous screen locally without re-fetch
          Navigator.pop(context, {
            'name': newName,
            'userName': newUserName,
            'rates': newRates,
            'about': newAbout,
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Error updating profile: $e"),
              backgroundColor: _primaryRed),
        );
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
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.black, size: 28),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      Center(
                        child: Text(
                          "Edit Profile",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _primaryRed),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: _primaryRed,
                            shape: BoxShape.circle,
                            border: Border.all(color: _primaryRed, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              _nameController.text.isNotEmpty
                                  ? _nameController.text[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _nameController.text.toUpperCase(),
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: _primaryRed),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildLabel("User Name"),
                  const SizedBox(height: 8),
                  _buildTextField(_userNameController),
                  const SizedBox(height: 20),
                  _buildLabel("Name"),
                  const SizedBox(height: 8),
                  _buildTextField(_nameController),
                  const SizedBox(height: 20),
                  _buildLabel("Rates"),
                  const SizedBox(height: 8),
                  _buildTextField(_ratesController),
                  const SizedBox(height: 20),
                  _buildLabel("About"),
                  const SizedBox(height: 8),
                  _buildTextField(_aboutController, maxLines: 3),
                  const SizedBox(height: 30),

                  // DONE BUTTON (Saves and Returns Data)
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 100,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          elevation: 4,
                        ),
                        child: const Text(
                          "Done",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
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

  // --- Helpers stay the same ---
  Widget _buildLabel(String text) {
    return Text(text,
        style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500, color: _primaryRed));
  }

  Widget _buildTextField(TextEditingController controller, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryRed, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryRed, width: 2.0),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label,
      {bool isActive = false, int? badgeCount}) {
    final Color color = isActive ? _primaryRed : Colors.black;
    return GestureDetector(
      onTap: () {
        if (index == 3 && !isActive) Navigator.pop(context);
        if (index == 0) Navigator.pushNamed(context, '/home');
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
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
                offset: const Offset(0, 10))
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
}
