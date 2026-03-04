import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

enum RecoveryStep { initial, entry, question, reset }

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Brand color
  final Color _brandRed = const Color(0xFF9B0000);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  RecoveryStep _currentStep = RecoveryStep.initial;
  bool _isLoading = false;
  bool _isPassVisible = false; // Toggle for password fields
  String? _question;
  String? _correctAnswer;
  String? _currentPassword; // Store the hash to re-auth
  String? _uid;
  bool _identityVerified = false; // Flag to allow update

  @override
  void dispose() {
    _emailController.dispose();
    _answerController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  // --- STEP 0: SELECTION ---

  void _showEmailInputDialog() {
    showDialog(
        context: context,
        builder: (context) {
          final TextEditingController tempEmail = TextEditingController();
          return AlertDialog(
            title: const Text("Reset via Email"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    "Enter your registered email address. We will send you a password reset link."),
                const SizedBox(height: 10),
                TextField(
                  controller: tempEmail,
                  decoration:
                      const InputDecoration(hintText: "e.g. user@gmail.com"),
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel")),
              TextButton(
                onPressed: () async {
                  final email = tempEmail.text.trim();
                  if (email.isNotEmpty) {
                    Navigator.pop(context);
                    _performSendEmail(email);
                  }
                },
                child: const Text("Send Link"),
              )
            ],
          );
        });
  }

  Future<void> _performSendEmail(String email) async {
    setState(() => _isLoading = true);
    try {
      debugPrint("PASSWORD_RESET: Starting password reset flow for $email");

      // 1. Pre-check: Does this user exist in our Database?
      // (Prevents "fake success" if Firebase has Enumeration Protection on)
      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      if (userSnap.docs.isEmpty) {
        debugPrint("PASSWORD_RESET: No account found in Firestore for $email");
        _showError("No account found with this email.");
        return;
      }

      debugPrint(
          "PASSWORD_RESET: User found in Firestore, proceeding to send email");

      debugPrint("PASSWORD_RESET: Sending password reset email to $email");

      // 2. Send the password reset email (using Firebase default settings)
      // Removed ActionCodeSettings as it can cause email delivery issues
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.toLowerCase(),
      );

      debugPrint("PASSWORD_RESET: Email sent successfully to $email");

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Link Sent"),
            content: Text(
                "A password reset link has been sent to $email.\n\nCheck your inbox (and spam folder), reset your password there, and then come back to Login."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (r) => false),
                child: const Text("Go to Login"),
              )
            ],
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint(
          "PASSWORD_RESET: FirebaseAuthException - Code: ${e.code}, Message: ${e.message}");

      if (e.code == 'user-not-found') {
        _showError("No user record found in Auth system.");
      } else if (e.code == 'invalid-email') {
        _showError("Invalid email address format.");
      } else if (e.code == 'user-disabled') {
        _showError("This account has been disabled.");
      } else if (e.code == 'too-many-requests') {
        _showError("Too many requests. Please try again later.");
      } else {
        _showError("Failed to send email: ${e.message ?? e.code}");
      }
    } catch (e) {
      debugPrint("PASSWORD_RESET: Unexpected error - $e");
      _showError("Failed to send email: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- STEP 1: FETCH QUESTION ---
  Future<void> _fetchQuestion() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError("Please enter your email.");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase()) // Query as lowercase
          .limit(1)
          .get();

      if (snap.docs.isEmpty) {
        _showError("No account found with this email.");
      } else {
        final data = snap.docs.first.data();
        _uid = snap.docs.first.id; // Capture UID
        _question = data['securityQuestion'];
        _correctAnswer = data['securityAnswer'];
        _currentPassword = data['password']; // Retrieve the stored hash

        if (_question == null ||
            _correctAnswer == null ||
            _currentPassword == null) {
          _showError(
              "No security question set for this account. Please contact support.");
        } else {
          setState(() => _currentStep = RecoveryStep.question);
        }
      }
    } catch (e) {
      _showError("Error searching for account: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- STEP 2: VERIFY ANSWER ---
  void _verifyAnswer() {
    final answer = _answerController.text.trim().toLowerCase();
    if (answer == _correctAnswer) {
      setState(() {
        _identityVerified = true;
        _currentStep = RecoveryStep.reset;
      });
    } else {
      _showError("Incorrect answer. Please try again.");
    }
  }

  // --- STEP 3: RESET PASSWORD ---
  Future<void> _handleReset() async {
    if (!_identityVerified || _uid == null) {
      _showError("Identity verification required.");
      return;
    }

    final newPass = _newPassController.text.trim();
    final confirmPass = _confirmPassController.text.trim();

    if (newPass.length < 6) {
      _showError("Password must be at least 6 characters.");
      return;
    }
    if (newPass != confirmPass) {
      _showError("Passwords do not match.");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final email = _emailController.text.trim();
      final String loginEmail = email.toLowerCase();

      // 1. Hash the new password
      final bytes = utf8.encode(newPass);
      final newHash = sha256.convert(bytes).toString();

      debugPrint(
          "RESET_FLOW: Attempting to sync Firebase Auth records for $loginEmail");

      // 2. Perform background re-authentication using the OLD HASH from our database
      // This is the "Key" that allows a write-only update for the user.
      await FirebaseAuth.instance.signOut();
      UserCredential userCredential;
      try {
        userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: loginEmail,
          password: _currentPassword!, // This is the old hash
        );
      } on FirebaseAuthException catch (authEx) {
        debugPrint(
            "RESET_FLOW: Sync Auth failed: [${authEx.code}] ${authEx.message}");

        // FAILSAFE: If Auth fails (e.g. account desynced), we STILL update Firestore
        // because we verified the user's identity via Security Question.
        // This fixes the "App Login" logic, but the "Firebase Auth" logic remains stale.
        // The LoginScreen has logic to detect this specific "Sync" state and warn the user.

        await _forceUpdateFirestoreOnly(newHash);

        if (mounted) _showPartialSuccessDialog();
        return;
      }

      // 3. Update Firebase Auth password with the NEW HASH
      if (userCredential.user != null) {
        try {
          await userCredential.user!.updatePassword(newHash);
        } on FirebaseAuthException catch (updEx) {
          _showError("Credential Update Failed: ${updEx.message}");
          return;
        }

        // 4. Update Firestore with the NEW HASH (CRITICAL FOR LOGIN)
        await FirebaseFirestore.instance.collection('users').doc(_uid).update({
          'password': newHash,
          'updatedAt': FieldValue.serverTimestamp(),
          'recoveryVerified': true,
        });

        debugPrint("RESET_FLOW: Full Sync SUCCESS.");
      }

      // 5. Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('signup_password');

      // 4. Clean State
      await FirebaseAuth.instance.signOut();

      if (mounted) _showSuccessDialog();
    } catch (e) {
      debugPrint("General Error during reset: $e");
      _showError("Failed to update records: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _forceUpdateFirestoreOnly(String newHash) async {
    await FirebaseFirestore.instance.collection('users').doc(_uid).update({
      'password': newHash,
      'updatedAt': FieldValue.serverTimestamp(),
      'recoveryVerified': true,
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("Update Successful!", style: TextStyle(color: _brandRed)),
        content:
            const Text("Your password has been changed. You can now login."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context)
                .pushNamedAndRemoveUntil('/login', (route) => false),
            child: const Text("Go to Login"),
          ),
        ],
      ),
    );
  }

  void _showPartialSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Internal Update Complete"),
        content: const Text(
            "We verified your identity and updated your App Profile.\n\nHowever, the Security Server was unreachable. You should be able to login now, but you might be asked to 'Sync' later."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context)
                .pushNamedAndRemoveUntil('/login', (route) => false),
            child: const Text("Go to Login"),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: _brandRed),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text("Security Recovery",
            style: TextStyle(
                color: _brandRed, fontWeight: FontWeight.bold, fontSize: 20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (_currentStep == RecoveryStep.initial) {
              Navigator.pop(context);
            } else if (_currentStep == RecoveryStep.entry) {
              setState(() => _currentStep = RecoveryStep.initial);
            } else if (_currentStep == RecoveryStep.question) {
              setState(() => _currentStep = RecoveryStep.entry);
            } else {
              setState(() => _currentStep = RecoveryStep.question);
            }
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

              // --- STEP TITLE ---
              Text(
                _getTitle(),
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 8),

              // --- STEP SUBTITLE ---
              Text(
                _getSubtitle(),
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 40),

              // --- DYNAMIC FIELDS ---
              if (_currentStep == RecoveryStep.initial) _buildSelectionUI(),
              if (_currentStep == RecoveryStep.entry) _buildEntryFields(),
              if (_currentStep == RecoveryStep.question) _buildQuestionFields(),
              if (_currentStep == RecoveryStep.reset) _buildResetFields(),

              const SizedBox(height: 40),

              // --- ACTION BUTTON ---
              if (_currentStep !=
                  RecoveryStep.initial) // Hide main button on initial step
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _getButtonAction(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brandRed,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(_getButtonText(),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTitle() {
    switch (_currentStep) {
      case RecoveryStep.initial:
        return "Choose Method";
      case RecoveryStep.entry:
        return "Account Search";
      case RecoveryStep.question:
        return "Verify Identity";
      case RecoveryStep.reset:
        return "New Credentials";
    }
  }

  String _getSubtitle() {
    switch (_currentStep) {
      case RecoveryStep.initial:
        return "How would you like to recover your password?";
      case RecoveryStep.entry:
        return "Enter the email you registered with.";
      case RecoveryStep.question:
        return "Please answer the security question you set during signup.";
      case RecoveryStep.reset:
        return "You've successfully verified your identity. Set a new password.";
    }
  }

  Widget _buildSelectionUI() {
    return Column(
      children: [
        _buildOptionCard(
          icon: Icons.email_outlined,
          title: "Reset via Email Link",
          subtitle:
              "We'll send a link to your inbox. You can reset it on the web.",
          onTap: _showEmailInputDialog,
        ),
        const SizedBox(height: 16),
        _buildOptionCard(
          icon: Icons.security,
          title: "Use Security Question",
          subtitle: "Answer the secret question you set up when you joined.",
          onTap: () => setState(() => _currentStep = RecoveryStep.entry),
        ),
      ],
    );
  }

  Widget _buildOptionCard(
      {required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: _brandRed.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: _brandRed, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Email Address"),
        _buildTextField(_emailController, "e.g. user@gmail.com",
            keyboardType: TextInputType.emailAddress),
      ],
    );
  }

  Widget _buildQuestionFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _brandRed.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _brandRed.withOpacity(0.2)),
          ),
          child: Text(
            _question ?? "Loading question...",
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: _brandRed),
          ),
        ),
        const SizedBox(height: 30),
        _buildLabel("Your Private Answer"),
        _buildTextField(_answerController, "Type your answer accurately"),
      ],
    );
  }

  Widget _buildResetFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("New Password"),
        _buildTextField(
          _newPassController,
          "Minimum 6 characters",
          obscure: !_isPassVisible,
          suffix: IconButton(
            icon: Icon(_isPassVisible ? Icons.visibility : Icons.visibility_off,
                color: _brandRed),
            onPressed: () => setState(() => _isPassVisible = !_isPassVisible),
          ),
        ),
        const SizedBox(height: 20),
        _buildLabel("Confirm Password"),
        _buildTextField(
          _confirmPassController,
          "Repeat password",
          obscure: !_isPassVisible,
          suffix: IconButton(
            icon: Icon(_isPassVisible ? Icons.visibility : Icons.visibility_off,
                color: _brandRed),
            onPressed: () => setState(() => _isPassVisible = !_isPassVisible),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black54)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint,
      {bool obscure = false, TextInputType? keyboardType, Widget? suffix}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[50],
        suffixIcon: suffix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _brandRed, width: 2)),
      ),
    );
  }

  String _getButtonText() {
    switch (_currentStep) {
      case RecoveryStep.initial:
        return "";
      case RecoveryStep.entry:
        return "Find My Account";
      case RecoveryStep.question:
        return "Verify Answer";
      case RecoveryStep.reset:
        return "Reset Password Now";
    }
  }

  VoidCallback _getButtonAction() {
    switch (_currentStep) {
      case RecoveryStep.initial:
        return () {};
      case RecoveryStep.entry:
        return _fetchQuestion;
      case RecoveryStep.question:
        return _verifyAnswer;
      case RecoveryStep.reset:
        return _handleReset;
    }
  }
}
