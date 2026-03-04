import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  // Brand Color
  final Color _primaryRed = const Color(0xFFB70D0D); // Deep Red

  // Text Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    // 1. Check for empty fields
    if (name.isEmpty || email.isEmpty || subject.isEmpty || message.isEmpty) {
      _showSnackBar("Please fill out all fields.");
      return;
    }

    // 2. Validate Word Count (Min 30 words)
    final words = message.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.length < 30) {
      _showSnackBar("Your message should be at least 30 words. Current: ${words.length}");
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      
      // 3. Save to Firestore
      await FirebaseFirestore.instance.collection('contacts').add({
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
        'userId': user?.uid, // Optional ID if logged in
        'submittedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSnackBar("Message Sent Successfully!", isError: false);
        
        // Clear form
        _nameController.clear();
        _emailController.clear();
        _subjectController.clear();
        _messageController.clear();
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar("Error sending message: $e");
      }
    }
  }

  void _showSnackBar(String text, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

              const SizedBox(height: 20),

              // 2. TITLE ("Contact Us")
              Center(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: "Contact ",
                        style: TextStyle(color: _primaryRed),
                      ),
                      const TextSpan(
                        text: "Us",
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 3. SUBTITLE
              const Center(
                child: Text(
                  "We’d love to hear from you! Please fill out the\nform below.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // 4. FORM FIELDS
              _buildLabel("Name"),
              const SizedBox(height: 8),
              _buildTextField(_nameController),

              const SizedBox(height: 20),

              _buildLabel("Email"),
              const SizedBox(height: 8),
              _buildTextField(_emailController, keyboardType: TextInputType.emailAddress),

              const SizedBox(height: 20),

              _buildLabel("Subject"),
              const SizedBox(height: 8),
              _buildTextField(_subjectController),

              const SizedBox(height: 20),

              _buildLabel("Message"),
              const SizedBox(height: 8),
              _buildTextField(_messageController, maxLines: 6), // Taller field

              const SizedBox(height: 40),

              // 5. SUBMIT BUTTON
              Center(
                child: SizedBox(
                  width: 160,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25), // Pill shape
                      ),
                      elevation: 5,
                      shadowColor: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Text(
                      "Submit",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  // --- Helper: Label Text ---
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600, // Semi-bold matches design
        color: _primaryRed,
      ),
    );
  }

  // --- Helper: Text Field ---
  Widget _buildTextField(TextEditingController controller, {int maxLines = 1, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 16, color: Colors.black),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryRed, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryRed, width: 2.0),
        ),
        isDense: true,
      ),
    );
  }
}