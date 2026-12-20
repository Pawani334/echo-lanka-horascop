import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;

  // Paste your Web OAuth Client ID from Firebase Console ->
  // Authentication -> Sign-in method -> Google -> Web SDK configuration -> Web client ID
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '841042081085-k48doshbfafpagg4ga8cab45dcb74kqk.apps.googleusercontent.com',
  );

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
    apiKey: 'AIzaSyC84nTfxPCc2a93VASo4VWsX52282ip9Jw',
    appId: '1:841042081085:android:628167c33a979d692e4154',
    messagingSenderId: '841042081085',
    projectId: 'kendara-bc717',
    storageBucket: 'kendara-bc717.firebasestorage.app',
  );
}
