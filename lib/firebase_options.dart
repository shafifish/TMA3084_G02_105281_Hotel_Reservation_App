// Generated from android/app/google-services.json.
//
// These values are not secrets. They ship inside every Android build and
// Firebase expects them to be public. Access is controlled by App Check
// and by the Firestore security rules, not by hiding this file.
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'This app is configured for Android only. Run it on an emulator '
        'or a phone.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for '
          '$defaultTargetPlatform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD6ZnwThRrNjn6dsAlZ-EqEm9isgSd5qEc',
    appId: '1:202331213233:android:01c7d8b68f69db1d310190',
    messagingSenderId: '202331213233',
    projectId: 'hotel-reservation-105281',
    storageBucket: 'hotel-reservation-105281.firebasestorage.app',
  );
}
