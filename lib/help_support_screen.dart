import 'package:flutter/material.dart';
// Can link the button to Contact Us if desired

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand Color
    const Color primaryRed = Color(0xFFB70D0D);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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

                    // 2. TITLE ("Help & Support")
                    Center(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(
                              text: "Help & ",
                              style: TextStyle(color: primaryRed),
                            ),
                            TextSpan(
                              text: "Support",
                              style: TextStyle(color: Colors.black),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 3. FAQs SECTION
                    const Row(
                      children: [
                        Text("💬 ", style: TextStyle(fontSize: 20)),
                        Text(
                          "FAQs:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildQAItem(
                      "Q1: How do I upload my first photo?",
                      "A: Tap the “+” icon on the home screen, select your photo, add a caption, and hit Share.",
                    ),
                    _buildQAItem(
                      "Q2: Can I edit my photos within Shutter Nova?",
                      "A: Yes! Use our built-in editing tools to crop, filter, and enhance your images before sharing.",
                    ),
                    _buildQAItem(
                      "Q3: How can I recover my account?",
                      "A: Go to Settings → Account → Recover Account, then follow the on-screen instructions or contact support for assistance.",
                    ),

                    const SizedBox(height: 24),

                    // 4. TUTORIALS SECTION
                    const Row(
                      children: [
                        Text("📘 ", style: TextStyle(fontSize: 20)),
                        Text(
                          "Tutorials & Guides:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildBulletPoint("Getting Started with Shutter Nova"),
                    _buildBulletPoint("Tips for Building Your Photography Portfolio"),
                    _buildBulletPoint("Understanding Privacy and Sharing Settings"),
                    _buildBulletPoint("How to Engage with the Community"),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // 5. CONTACT SUPPORT BUTTON (Fixed at bottom)
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0, top: 10),
              child: SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to Contact Us Screen
                    Navigator.pushNamed(context, '/contact_us');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                    shadowColor: Colors.black.withValues(alpha: 0.3),
                  ),
                  child: const Text(
                    "Contact Support",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper: Q&A Item ---
  Widget _buildQAItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600, // Semi-bold for question
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper: Bullet Point Item ---
  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}