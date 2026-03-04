// File generated manually based on android/app/google-services.json
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not yet configured. Run `flutterfire configure` to generate web options.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not yet configured. Run `flutterfire configure` to generate iOS options.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'macOS is not yet configured. Run `flutterfire configure` to generate macOS options.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Windows is not yet configured. Run `flutterfire configure` to generate Windows options.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Linux is not yet configured. Run `flutterfire configure` to generate Linux options.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAJXMShmcoz2drw-uvrHrZlr6WvYBJLobc',
    appId: '1:597563199112:android:07b2ab0e15efaae661d93d',
    messagingSenderId: '597563199112',
    projectId: 'madproject-8a0a0',
    storageBucket: 'madproject-8a0a0.firebasestorage.app',
  );
}
