import 'dart:async';
import 'package:flutter/material.dart';

class UploadSuccessScreen extends StatefulWidget {
  const UploadSuccessScreen({super.key});

  @override
  State<UploadSuccessScreen> createState() => _UploadSuccessScreenState();
}

class _UploadSuccessScreenState extends State<UploadSuccessScreen> {
  // Brand Color
  final Color _brandRed = const Color(0xFFB70D0D);

  @override
  void initState() {
    super.initState();
    // Wait 3 seconds, then navigate to Home Screen
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        // Clear history and go to Home
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. HEADER TITLE
              Text(
                "Photos",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _brandRed,
                ),
              ),

              const SizedBox(height: 40),

              // 2. UPLOADED IMAGE (Mockup)
              Container(
                width: double.infinity,
                height: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    // Using the "couple on beach" asset from your previous requests
                    image: AssetImage('assets/post_image_2.png'),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 3. SUCCESS MESSAGE CAPSULE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _brandRed, width: 2.0),
                ),
                child: Center(
                  child: Text(
                    "Image uploaded successfully!",
                    style: TextStyle(
                      color: _brandRed, // Dark red text
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}