import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return android; // Update with iOS config if available
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TODO: Replace with your actual web Firebase config from Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDZ4hF1Vs5rchW8yp8_mvVgOhX1NpLQTa4',
    appId: '1:78783030199:android:49daa099bee56e183bfe32',
    messagingSenderId: '78783030199',
    projectId: 'credify-29e5c',
    storageBucket: 'credify-29e5c.firebasestorage.app',
    authDomain: 'credify-29e5c.firebaseapp.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDZ4hF1Vs5rchW8yp8_mvVgOhX1NpLQTa4',
    appId: '1:78783030199:android:49daa099bee56e183bfe32',
    messagingSenderId: '78783030199',
    projectId: 'credify-29e5c',
    storageBucket: 'credify-29e5c.firebasestorage.app',
  );
}
