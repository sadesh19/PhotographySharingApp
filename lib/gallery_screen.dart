import 'package:flutter/material.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color brandRed = const Color(0xFFB70D0D);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: brandRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Select Photo",
          style: TextStyle(color: brandRed, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: 24, // Number of "Gallery" photos
        itemBuilder: (context, index) {
          final String imageUrl = 'https://picsum.photos/seed/gallery_$index/400/400';
          return GestureDetector(
            onTap: () => Navigator.pop(context, imageUrl), // Return selected image
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }
}