import 'package:flutter/material.dart';
import 'choose_category_screen.dart'; // <--- IMPORT ADDED

class LoginSuccessScreen extends StatelessWidget {
  const LoginSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand color from CSS (#9F0707)
    const brandRed = Color(0xFF9F0707);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        // Using Column to stack the top image section and the bottom content
        child: Column(
          children: [

            // --- TOP IMAGE SECTION (Stack) ---
            ClipRRect(
              // The curved bottom corners (Radius 50)
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
              child: Stack(
                children: [
                  // 1. The Background Image
                  SizedBox(
                    height: size.height * 0.45, // Approx 45% of screen height
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/leaf_background.jpg', // Make sure this matches your file name
                      fit: BoxFit.cover,
                    ),
                  ),

                  // 2. Dark Overlay
                  Container(
                    height: size.height * 0.45,
                    width: double.infinity,
                    color: Colors.black.withValues(alpha: 0.2),
                  ),

                  // 3. Centered Text Overlay
                  const Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "The Right Place\nTo Choose\nYour Best\nPhotographs!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 28,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- LOWER CONTENT SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rich Text: "YOU are logged in..."
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 24,
                        fontFamily: 'Roboto',
                        height: 1.4,
                        color: Colors.black,
                      ),
                      children: [
                        TextSpan(
                          text: "YOU ",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: brandRed,
                          ),
                        ),
                        TextSpan(
                          text: "are logged\nin successfully to\n",
                          style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 22,
                          ),
                        ),
                        TextSpan(
                          text: "Shutter Nova",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: brandRed,
                            fontSize: 26,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // --- "Get Started" Button ---
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: brandRed,
                      borderRadius: BorderRadius.circular(200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          offset: const Offset(0, 10),
                          blurRadius: 35,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(200),
                        onTap: () {
                          // --- NAVIGATION LOGIC ADDED HERE ---
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ChooseCategoryScreen()),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Get Started",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}