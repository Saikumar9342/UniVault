import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'core/config/secrets.dart';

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: Secrets.webApiKey,
    appId: Secrets.webAppId,
    messagingSenderId: Secrets.messagingSenderId,
    projectId: Secrets.projectId,
    authDomain: '${Secrets.projectId}.firebaseapp.com',
    storageBucket: Secrets.storageBucket,
    measurementId: 'G-85DW5EZ6FR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: Secrets.androidApiKey,
    appId: Secrets.androidAppId,
    messagingSenderId: Secrets.messagingSenderId,
    projectId: Secrets.projectId,
    storageBucket: Secrets.storageBucket,
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: Secrets.iosApiKey,
    appId: Secrets.iosAppId,
    messagingSenderId: Secrets.messagingSenderId,
    projectId: Secrets.projectId,
    storageBucket: Secrets.storageBucket,
    iosBundleId: 'com.univault.app',
  );
}