import 'dart:ui';
import 'package:flutter/material.dart';
import 'delete_post_screen.dart';
import 'edit_post_screen.dart';

class PostOptionsModal extends StatelessWidget {
  final String postId;
  final String imageUrl;
  final String currentCaption;
  final String userName;

  const PostOptionsModal({
    super.key,
    required this.postId,
    required this.imageUrl,
    required this.currentCaption,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4), // Decreased opacity as requested
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // Glassmorphism effect
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 40.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
          const Text(
            'Options:',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),

          // --- DELETE POST OPTION (Now just navigates) ---
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              // 1. Close the BottomSheet first
              Navigator.pop(context);

              // 2. Open Delete Screen with transparency
              Navigator.push(
                context,
                PageRouteBuilder(
                  opaque: false, // Essential for showing background screen
                  barrierDismissible: true,
                  pageBuilder: (context, _, __) => DeletePostScreen(postId: postId),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                'Delete post',
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),
          ),

          const Divider(height: 1),

          // --- EDIT POST OPTION ---
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              // 1. Navigate to EditPostScreen (don't pop modal yet so we can return value)
              final String? newCaption = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditPostScreen(
                    postId: postId,
                    currentCaption: currentCaption,
                    imageUrl: imageUrl,
                    userName: userName,
                  ),
                ),
              );

              // 2. Propagate the new caption back to the calling screen
              if (context.mounted) {
                Navigator.pop(context, newCaption);
              }
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                'Edit Post',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }
}