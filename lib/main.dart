import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// --- SCREEN IMPORTS ---
import 'splash_screen.dart';
import 'welcome_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'login_success_screen.dart';
import 'forgot_password_screen.dart';
import 'choose_category_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'edit_profile_screen.dart';
import 'contact_us_screen.dart';
import 'help_support_screen.dart';
import 'about_us_screen.dart';
import 'settings_screen.dart';
import 'go_to_settings_screen.dart';
import 'create_post_screen.dart';
import 'logout_screen.dart';
import 'upload_success_screen.dart';
import 'single_post_view.dart';
import 'edit_post_screen.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Initialize Firebase

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand color definition
    const Color brandRed = Color(0xFFB70D0D);

    return MaterialApp(
      title: 'Shutter Nova',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Global brand color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandRed,
          primary: brandRed,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),

      home: const SplashScreen(),

      // --- ROUTES TABLE ---
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/login_success': (context) => const LoginSuccessScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/choose_category': (context) => const ChooseCategoryScreen(),
        '/home': (context) => const HomeScreen(),
        '/search': (context) => const SearchScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
        '/contact_us': (context) => const ContactUsScreen(),
        '/help_support': (context) => const HelpSupportScreen(),
        '/about_us': (context) => const AboutUsScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/go_to_settings': (context) => const GoToSettingsScreen(),
        '/create_post': (context) => const CreatePostScreen(),
        '/logout': (context) => const LogoutScreen(),
        '/upload_success': (context) => const UploadSuccessScreen(),

        // Named routes for screens that usually require parameters
        '/single_post': (context) => const SinglePostView(
              passedImageUrl: '',
              likes: 0,
              comments: 0,
              reposts: 0,
            ),
        '/edit_post': (context) => const EditPostScreen(
              postId: '',
              currentCaption: '',
              imageUrl: '',
              userName: '',
            ),
      },
    );
  }
}
