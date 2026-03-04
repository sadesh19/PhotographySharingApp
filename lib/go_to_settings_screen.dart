import 'package:flutter/material.dart';

class GoToSettingsScreen extends StatelessWidget {
  const GoToSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Make the scaffold background transparent so the previous screen shows through
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 1. Semi-transparent overlay to dim the background
          GestureDetector(
            onTap: () {
              // Tapping outside the button closes the overlay
              Navigator.pop(context);
            },
            child: Container(
              color: Colors.black.withValues(alpha: 0.5),
              width: double.infinity,
              height: double.infinity,
            )

          ),

          // 2. The "Settings" Button
          Positioned(
            top: 50, // Adjust based on your status bar height
            right: 20,
            child: SafeArea(
              child: GestureDetector(
                onTap: () {
                  // Close this overlay and go to Settings Screen
                  Navigator.popAndPushNamed(context, '/settings');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Settings",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 12),
                      // Three dots icon
                      Icon(Icons.more_vert, color: Colors.black, size: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}