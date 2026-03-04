import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand Color
    const Color primaryRed = Color(0xFFB70D0D);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. HEADER (Back Icon)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: primaryRed, size: 28),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              const SizedBox(height: 20),

              // 2. TITLE ("Settings")
              Center(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: "Setting",
                        style: TextStyle(color: primaryRed),
                      ),
                      TextSpan(
                        text: "s",
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 60),

              // 3. SETTINGS MENU ITEMS
              _buildSettingsItem(context, "Edit Profile", () {
                Navigator.pushNamed(context, '/edit_profile');
              }),
              _buildSettingsItem(context, "Log out", () {
                // Navigate back to Welcome/Login and remove all history
                Navigator.pushNamedAndRemoveUntil(
                    context, '/welcome', (route) => false);
              }),
              _buildSettingsItem(context, "Contact  Us", () {
                Navigator.pushNamed(context, '/contact_us');
              }),
              _buildSettingsItem(context, "Help & Support", () {
                Navigator.pushNamed(context, '/help_support');
              }),
              _buildSettingsItem(context, "Reset Password", () {
                Navigator.pushNamed(context, '/forgot_password');
              }),
              _buildSettingsItem(context, "About Us", () {
                Navigator.pushNamed(context, '/about_us');
              }),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper: Settings Item ---
  Widget _buildSettingsItem(BuildContext context, String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SizedBox(
          width: double.infinity,
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}