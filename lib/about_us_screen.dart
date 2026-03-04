import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand Color
    const Color primaryRed = Color(0xFFB70D0D);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. HEADER (Back Icon)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              const SizedBox(height: 10),

              // 2. TITLE ("About Us")
              Center(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: "About ",
                        style: TextStyle(color: primaryRed),
                      ),
                      TextSpan(
                        text: "Us",
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 3. INTRO QUOTE
              const Text(
                "“At Shutter Nova, we believe every photo tells a story worth sharing. Our mission is to inspire creativity, connect photographers worldwide, and make visual storytelling accessible to everyone.”",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 40),

              // 4. "About Shutter Nova" SECTION
              _buildSectionHeader("📸 About Shutter Nova:", primaryRed),
              const SizedBox(height: 16),
              const Text(
                "Shutter Nova is a next-generation photo-sharing platform designed for both aspiring and professional photographers. We provide a space where creativity shines — users can upload, edit, and showcase their work while discovering inspiration from a global community of artists. Whether you’re capturing fleeting moments, exploring visual art, or building your photography portfolio, Shutter Nova is where your journey begins.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 30),

              // 5. "Team Highlights" SECTION
              _buildSectionHeader("👥 Team Highlights:", primaryRed),
              const SizedBox(height: 16),
              const Text(
                "Behind Shutter Nova is a passionate team of photographers, designers, and tech innovators who understand the art and heart behind every image. We’re driven by a shared vision: to make photography more social, inspiring, and limitless.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper: Section Header ---
  Widget _buildSectionHeader(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }
}