import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPostScreen extends StatefulWidget {
  final String postId;
  final String currentCaption;
  final String imageUrl;
  final String userName;

  const EditPostScreen({
    super.key,
    required this.postId,
    required this.currentCaption,
    required this.imageUrl,
    required this.userName,
  });

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  late TextEditingController _captionController;
  final Color _brandRed = const Color(0xFFB70D0D);

  @override
  void initState() {
    super.initState();
    // Use widget.currentCaption to initialize the controller
    _captionController = TextEditingController(text: widget.currentCaption);
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final newCaption = _captionController.text.trim();

    try {
      // 1. Update Firestore
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .update({'caption': newCaption});

      if (mounted) {
        // 2. Return the new text to the calling screen
        Navigator.pop(context, newCaption);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Changes saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating post: $e')),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Photo', style: TextStyle(color: Colors.black)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 10, bottom: 10),
            child: ElevatedButton(
              onPressed: _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.imageUrl, // Uses the passed imageUrl
                  height: 350,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 350,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, size: 50),
                  ),
                ),
              ),
            ),
            _buildCaptionSection(),

            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                  "Other Photos",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFB70D0D))
              ),
            ),
            _buildOtherPhotosGrid(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 12, backgroundColor: _brandRed),
          const SizedBox(width: 8),
          Text(
              widget.userName.toLowerCase(),
              style: TextStyle(fontWeight: FontWeight.bold, color: _brandRed, fontSize: 13)
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _captionController,
              autofocus: false,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: "Edit caption...",
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              maxLines: null,
            ),
          ),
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
          if (!snapshot.hasData) return const SizedBox.shrink();
          
          final docs = snapshot.data!.docs.where((doc) => doc.id != widget.postId).take(6).toList();

          if (docs.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text("No other photos found.", style: TextStyle(color: Colors.grey, fontSize: 12)),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String imageUrl = data['imageUrl'] ?? "";
              final String postId = docs[index].id;
              final String caption = data['caption'] ?? "";
              final String userName = data['userName'] ?? "User";

              return GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditPostScreen(
                        postId: postId,
                        currentCaption: caption,
                        imageUrl: imageUrl,
                        userName: userName,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => 
                      Container(color: Colors.grey[200]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}