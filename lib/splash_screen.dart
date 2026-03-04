// File: splash_screen.dart

import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Define the time the splash screen will be displayed (e.g., 3 seconds)
  static const int _splashDuration = 3;

  @override
  void initState() {
    super.initState();
    // Start a timer to navigate after the splash duration
    Timer(const Duration(seconds: _splashDuration), () {
      // Navigate to the next screen (e.g., WelcomeScreen)
      // The pushReplacementNamed method prevents the user from navigating back to the splash screen.
      Navigator.of(context).pushReplacementNamed('/welcome');
    });
  }

  // Helper widget to build the "Shutter Nova" logo structure
  Widget _buildLogo() {
    // Define the main red color used in the app's theme
    const Color brandColor = Color(0xFF9B0000);

    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // "Shutter" text (Dark Red)
        Text(
          'Shutter',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: brandColor,
          ),
        ),

        // "N O v a" with the camera icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // "N" (Red)
            Text(
              'N',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: brandColor,
              ),
            ),

            // Camera Icon (Red)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.0),
              child: Icon(
                Icons.photo_camera_outlined, // A good substitute for the logo camera
                size: 40,
                color: brandColor,
              ),
            ),

            // "va" (Black)
            Text(
              'va',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // White background as seen in the image
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // The Logo/Text Content
            _buildLogo(),

            // Optional: Placeholder for the 'Swipe Up' button or indicator at the bottom
            // I'll assume the button seen at the bottom is part of the next screen,
            // bu-t I'll add a placeholder SizedBox here to show where it would go.
            const SizedBox(height: 150),
          ],
        ),
      ),
    );
  }
}