import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'login_success_screen.dart'; // Import the success screen

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Brand color
  final Color brandRed = const Color(0xFF9B0000);

  // Controllers to capture text input
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _securityAnswerController = TextEditingController();

  // State variables
  bool isPasswordVisible = false;
  bool isTermsAccepted = false;
  String? _selectedQuestion;

  final List<String> _securityQuestions = [
    "What was the name of your first pet?",
    "In what city were you born?",
    "What is your mother's maiden name?",
    "What was your first car?",
    "What is your favorite book?",
  ];

  @override
  void dispose() {
    // Clean up controllers when the widget is removed
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _securityAnswerController.dispose();
    super.dispose();
  }

  // --- VALIDATION FUNCTION ---
  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Validate Name
    if (name.isEmpty) {
      _showSnackBar("Please enter your full name.");
      return;
    }

    // 2. Validate Email (Must be @gmail.com)
    if (email.isEmpty || !email.endsWith("@gmail.com")) {
      _showSnackBar("Please enter a valid @gmail.com address.");
      return;
    }

    // 3. Validate Password (Min 6 chars)
    if (password.isEmpty || password.length < 6) {
      _showSnackBar("Password must be at least 6 characters.");
      return;
    }

    // 4. Validate Security Question
    if (_selectedQuestion == null) {
      _showSnackBar("Please select a security question.");
      return;
    }
    if (_securityAnswerController.text.trim().isEmpty) {
      _showSnackBar("Please provide an answer to your security question.");
      return;
    }

    // 5. Validate Terms
    if (!isTermsAccepted) {
      _showSnackBar("Please accept the terms to continue.");
      return;
    }

  // --- FIREBASE EMAIL VERIFICATION FLOW ---
    try {
      // 1. Hash the password immediately
      final bytes = utf8.encode(password);
      final hash = sha256.convert(bytes).toString();

      // 2. Create User in Firebase Auth using the HASH as the password
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.toLowerCase(),
        password: hash,
      );

      // 3. Save User to Firestore with Hashed Password
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email.toLowerCase(), // Store as lowercase
        'password': hash, 
        'securityQuestion': _selectedQuestion,
        'securityAnswer': _securityAnswerController.text.trim().toLowerCase(), // normalize
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Send Verification Email
      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        await userCredential.user!.sendEmailVerification();
      }

      // 4. Show Success Dialog
      _showSuccessDialog();

      // Clear local prefs if we were using them
      // We don't strictly need them anymore for link flow, but clearing just in case
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('signup_name');
      await prefs.remove('signup_email');
      await prefs.remove('signup_password');

    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _showSnackBar("This email is already registered. Please log in.");
      } else if (e.code == 'weak-password') {
        _showSnackBar("The password provided is too weak.");
      } else {
        _showSnackBar("Sign up failed: ${e.message}");
      }
    } catch (e) {
      _showSnackBar("Error signing up: $e");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text("Account Created", style: TextStyle(color: brandRed)),
          content: const Text(
            "We have sent a verification link to your email.\n\n"
            "Please verify your email address before logging in.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Navigate to Login Screen
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to Login/Welcome (assumes pushed from there)
              },
              child: const Text("OK, Go to Login"),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brandRed,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // --- TITLE ---
              Text(
                "Sign up to Shutter Nova",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: brandRed,
                ),
              ),
              const SizedBox(height: 8),

              // --- SUBTITLE ---
              Text(
                "Enter your email, we will text you a verification code",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 30),

              // --- INPUT 1: FULL NAME ---
              _buildLabel("Full Name", brandRed),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameController, // Pass controller
                hintText: "enter your name",
                borderColor: brandRed,
              ),

              const SizedBox(height: 20),

              // --- INPUT 2: EMAIL ---
              _buildLabel("Email", brandRed),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _emailController, // Pass controller
                hintText: "example@gmail.com",
                borderColor: brandRed,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),

              // --- INPUT 3: PASSWORD ---
              _buildLabel("Password", brandRed),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController, // Pass controller
                obscureText: !isPasswordVisible,
                decoration: InputDecoration(
                  hintText: "enter password",
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: brandRed),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: brandRed, width: 2),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: brandRed,
                    ),
                    onPressed: () {
                      setState(() {
                        isPasswordVisible = !isPasswordVisible;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- INPUT 4: SECURITY QUESTION ---
              _buildLabel("Security Question", brandRed),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: brandRed, width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedQuestion,
                    hint: const Text("Select a question"),
                    isExpanded: true,
                    items: _securityQuestions.map((String q) {
                      return DropdownMenuItem<String>(
                        value: q,
                        child: Text(q, style: const TextStyle(fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedQuestion = val),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- INPUT 5: SECURITY ANSWER ---
              _buildLabel("Security Answer", brandRed),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _securityAnswerController,
                hintText: "Your answer",
                borderColor: brandRed,
              ),

              const SizedBox(height: 20),

              // --- TERMS CHECKBOX ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: isTermsAccepted,
                      activeColor: brandRed,
                      side: const BorderSide(color: Colors.black, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (val) {
                        setState(() {
                          isTermsAccepted = val ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            height: 1.4
                        ),
                        children: [
                          const TextSpan(text: "By registering you accept our "),
                          TextSpan(
                            text: "Terms of Use",
                            style: TextStyle(
                                color: brandRed,
                                fontWeight: FontWeight.bold
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                debugPrint("Terms Clicked");
                              },
                          ),
                          const TextSpan(text: " and "),
                          TextSpan(
                            text: "Privacy Policy.",
                            style: TextStyle(
                                color: brandRed,
                                fontWeight: FontWeight.bold
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                debugPrint("Privacy Policy Clicked");
                              },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // --- CONTINUE BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _handleSignUp, // Call the validation function
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, // Added controller parameter
    required String hintText,
    required Color borderColor,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller, // Bound controller
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[500]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 2),
        ),
      ),
    );
  }
}