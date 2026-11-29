import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA_DemoApiKeyForDefesaCivilRSMonitoring',
    appId: '1:1004928172938:android:a3f91b72e482c91a',
    messagingSenderId: '1004928172938',
    projectId: 'monitoramento-hidro-rs',
    storageBucket: 'monitoramento-hidro-rs.appspot.com',
  );
}
