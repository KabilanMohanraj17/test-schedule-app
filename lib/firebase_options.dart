// File generated manually to match FlutterFire CLI output.
// Provides Firebase configuration for web and Android.
// ignore_for_file: type=lint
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
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCyZDQtlq1vB0OzI6WC9MgxhLp3lDW6JG0',
    appId: '1:238199686120:web:7b3e813685dbfcb11e5a5d',
    messagingSenderId: '238199686120',
    projectId: 'test-schedule-app',
    authDomain: 'test-schedule-app.firebaseapp.com',
    storageBucket: 'test-schedule-app.firebasestorage.app',
    measurementId: 'G-VKWB86YKH3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAIxaDGYKzwawWyCSGNR3PS0ZvLnwgGBhU',
    appId: '1:238199686120:android:b8bc06dac163ee331e5a5d',
    messagingSenderId: '238199686120',
    projectId: 'test-schedule-app',
    storageBucket: 'test-schedule-app.firebasestorage.app',
  );
}
