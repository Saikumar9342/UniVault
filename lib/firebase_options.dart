// This file configures the initialization of Firebase.
// Replace all values with your actual Firebase project config from the Firebase Console.
// Run: flutterfire configure (requires Firebase CLI & FlutterFire CLI)

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ──────────────────────────────────────────────
  // REPLACE THESE VALUES WITH YOUR OWN FROM FIREBASE CONSOLE
  // ──────────────────────────────────────────────

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7gYlY3VvNRavJ51axCaMl3-rY6S33d8s',
    appId: '1:147849062396:web:b885eda247449479097479',
    messagingSenderId: '147849062396',
    projectId: 'univault-fe521',
    authDomain: 'univault-fe521.firebaseapp.com',
    storageBucket: 'univault-fe521.firebasestorage.app',
    measurementId: 'G-85DW5EZ6FR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBT-IGrSbRl6htLWjXryW8nh4rIMN-AJAg',
    appId: '1:147849062396:android:98b788d965097f47097479',
    messagingSenderId: '147849062396',
    projectId: 'univault-fe521',
    storageBucket: 'univault-fe521.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAOKilFIQAGe8IOAwYUFa7_uavpHtAcNmc',
    appId: '1:147849062396:ios:1b6747ffe80d779a097479',
    messagingSenderId: '147849062396',
    projectId: 'univault-fe521',
    storageBucket: 'univault-fe521.firebasestorage.app',
    iosBundleId: 'com.univault.app',
  );

}