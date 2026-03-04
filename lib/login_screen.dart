import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'forgot_password_screen.dart';
import 'login_success_screen.dart'; // <--- Import Success Screen

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final Color _brandRed = const Color(0xFF9B0000);

  // Controllers to retrieve text input
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // ValueNotifier for password visibility
  final ValueNotifier<bool> isPasswordVisible = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- VALIDATION & LOGIN LOGIC ---
  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Validate Email
    if (email.isEmpty || !email.endsWith("@gmail.com")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter a valid @gmail.com address."),
          backgroundColor: _brandRed,
        ),
      );
      return;
    }

    // 2. Validate Password
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter your password."),
          backgroundColor: _brandRed,
        ),
      );
      return;
    }

    try {
      // 3. User Existence Check (Restricted Login)
      final QuerySnapshot result = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (result.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("User not registered. Please sign up first."),
            backgroundColor: _brandRed,
          ),
        );
        return;
      }

      // 4. Proceed to Login (Strict Verification Flow)
      // Always sign out first to clear any stale state
      await FirebaseAuth.instance.signOut();

      // Normalize credentials
      final String loginEmail = email.toLowerCase();
      final bytes = utf8.encode(password);
      final hash = sha256.convert(bytes).toString();

      // 5. Attempt Login (Self-Healing Strategy)
      // Strategy:
      // A. Try Hashed Password (Standard App Flow)
      // B. If that fails, Try Plain Password (Email Reset Flow)
      // C. If Plain works -> HEAL THE ACCOUNT (Update Auth & DB to Hash)

      UserCredential userCredential;
      bool needsHealing = false;

      try {
        // Attempt A: Login with HASH
        userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: loginEmail,
          password: hash,
        );
      } on FirebaseAuthException catch (authEx) {
        if (authEx.code == 'invalid-credential' ||
            authEx.code == 'wrong-password') {
          // Attempt B: Login with PLAIN text (User might have reset via Email Link)
          try {
            userCredential =
                await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: loginEmail,
              password: password, // Plain text
            );
            // If we get here, Plain text worked. We need to heal.
            needsHealing = true;
          } on FirebaseAuthException catch (_) {
            // Both Hash and Plain failed. Genuine wrong password.
            _showError("Incorrect email or password.");
            return;
          }
        } else {
          // Some other error (network, too many requests, etc)
          if (authEx.code == 'too-many-requests') {
            _showError("Too many failed attempts. Please wait 15 minutes.");
          } else if (authEx.code == 'user-not-found') {
            _showError("No user found with this email.");
          } else {
            _showError("Login failed: ${authEx.message}");
          }
          return;
        }
      }

      // 6. Heal Account if needed
      if (needsHealing && userCredential.user != null) {
        debugPrint("LOGIN: Detected Email Reset. Healing account...");
        try {
          // A. Update Auth to Hash
          await userCredential.user!.updatePassword(hash);

          // B. Update Firestore to Hash
          // We can safely update Firestore because we just proved identity via Auth
          await FirebaseFirestore.instance
              .collection('users')
              .where('email', isEqualTo: loginEmail)
              .limit(1)
              .get()
              .then((snapshot) {
            if (snapshot.docs.isNotEmpty) {
              snapshot.docs.first.reference.update({
                'password': hash,
                'recoveryVerified': true, // Mark as verified
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Account synchronized successfully."),
              backgroundColor: Colors.green[700],
              duration: const Duration(seconds: 2),
            ),
          );
        } catch (e) {
          debugPrint("Healing Failed: $e");
          // Non-fatal. Use might just have to "heal" again next time or use old plain pass.
        }
      }

      // 7. Check Verification (Email Verified OR Recovery Verified)
      // We check the Firestore flag again to be sure (or just rely on our logic)
      bool isRecoveryVerified = false;
      try {
        // Re-fetch strictly for the flag if we didn't just heal
        if (needsHealing) {
          isRecoveryVerified = true;
        } else {
          // Quick fetch or reuse 'result' if valid (result from line 62 is technically valid for initial read)
          final r = await FirebaseFirestore.instance
              .collection('users')
              .doc(userCredential.user!.uid)
              .get();
          if (r.exists) {
            isRecoveryVerified = r.data()?['recoveryVerified'] ?? false;
          }
        }
      } catch (e) {
        debugPrint("Flag check error: $e");
      }

      if (userCredential.user != null &&
          !userCredential.user!.emailVerified &&
          !isRecoveryVerified) {
        await FirebaseAuth.instance.signOut();
        _showVerificationDialog(userCredential); // Helper method
        return;
      }

      // SUCCESS
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoginSuccessScreen()),
        );
      }
    } catch (e) {
      _showError("An unexpected error occurred: $e");
    }
  }

  void _showVerificationDialog(UserCredential credential) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Please verify your email before logging in."),
        backgroundColor: _brandRed,
        action: SnackBarAction(
          label: "Resend Email",
          textColor: Colors.white,
          onPressed: () async {
            await credential.user?.sendEmailVerification();
          },
        ),
      ),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: _brandRed),
    );
  }

  void _showSyncWarning() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
            "Authentication out of sync. Please use 'Security Recovery' once to synchronize your credentials."),
        backgroundColor: Colors.orange[800],
        duration: const Duration(seconds: 6),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // --- Header Section ---
              _buildHeader(),
              const SizedBox(height: 40),

              // --- Input Field Section ---
              _buildInputFields(),
              const SizedBox(height: 10),

              // --- Forgot Password & Login Button ---
              _buildLoginActions(),
              const SizedBox(height: 30),

              const SizedBox(height: 20), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  // ==================== Section Widgets ====================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Log in to Shutter Nova',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _brandRed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the email you registered with.',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildInputFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Email Field
        _buildLabel('Email'),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _emailController, // Bind controller
          hintText: 'enter your email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),

        // Password Field
        _buildLabel('Password'),
        const SizedBox(height: 8),
        ValueListenableBuilder<bool>(
          valueListenable: isPasswordVisible,
          builder: (context, isVisible, child) {
            return _buildTextField(
              controller: _passwordController, // Bind controller
              hintText: 'enter password',
              obscureText: !isVisible,
              suffixIcon: IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: _brandRed,
                ),
                onPressed: () {
                  isPasswordVisible.value = !isVisible;
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoginActions() {
    return Column(
      children: [
        // Forgot Password Button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ForgotPasswordScreen()),
              );
            },
            child: Text(
              'Forgot Password?',
              style: TextStyle(
                color: _brandRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Main Login Button
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _handleLogin, // Call the validation function
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(40.0),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Log in',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== Helper Widgets ====================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: _brandRed,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    final outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
    );

    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400]),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: outlineInputBorder,
        focusedBorder: outlineInputBorder.copyWith(
          borderSide: BorderSide(color: _brandRed, width: 1.5),
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
