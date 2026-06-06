// Stub firebase_options.dart — replace with real values from `flutterfire configure`
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
    }
  }

  // TODO: replace all placeholder values with real Firebase project config
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:web:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'scrambitflutter2',
    authDomain: 'scrambitflutter2.firebaseapp.com',
    databaseURL: 'https://scrambitflutter2-default-rtdb.firebaseio.com',
    storageBucket: 'scrambitflutter2.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'scrambitflutter2',
    databaseURL: 'https://scrambitflutter2-default-rtdb.firebaseio.com',
    storageBucket: 'scrambitflutter2.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:ios:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'scrambitflutter2',
    databaseURL: 'https://scrambitflutter2-default-rtdb.firebaseio.com',
    storageBucket: 'scrambitflutter2.appspot.com',
    iosBundleId: 'com.example.scrambitflutter2',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:ios:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'scrambitflutter2',
    databaseURL: 'https://scrambitflutter2-default-rtdb.firebaseio.com',
    storageBucket: 'scrambitflutter2.appspot.com',
    iosBundleId: 'com.example.scrambitflutter2',
  );
}
