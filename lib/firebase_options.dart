import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAlaDlSbw0-CSh7HHDXCA0ldyI9O0bmHBk',
    appId: '1:841042081085:web:76a3efa0c00b9cfa2e4154',
    messagingSenderId: '841042081085',
    projectId: 'kendara-bc717',
    authDomain: 'kendara-bc717.firebaseapp.com',
    storageBucket: 'kendara-bc717.firebasestorage.app',
    measurementId: 'G-WS251RHRXF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAlaDlSbw0-CSh7HHDXCA0ldyI9O0bmHBk',
    appId: '1:841042081085:android:628167c33a979d692e4154',
    messagingSenderId: '841042081085',
    projectId: 'kendara-bc717',
    storageBucket: 'kendara-bc717.firebasestorage.app',
  );
}
