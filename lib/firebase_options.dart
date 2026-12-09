// File generated for Firebase project `eventus-dispatch-zjkgw0`.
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
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDRBpRqwOWlTZIOCHg1pAhF-d58pVURjUw',
    appId: '1:806081485924:web:b70591b5a780626c435371',
    messagingSenderId: '806081485924',
    projectId: 'eventus-dispatch-zjkgw0',
    authDomain: 'eventus-dispatch-zjkgw0.firebaseapp.com',
    databaseURL: 'https://eventus-dispatch-zjkgw0-default-rtdb.firebaseio.com',
    storageBucket: 'eventus-dispatch-zjkgw0.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBDpd9a6F5JeQSmyfVnhp24v6CoVevb1HY',
    appId: '1:806081485924:android:d526b4587544ead1435371',
    messagingSenderId: '806081485924',
    projectId: 'eventus-dispatch-zjkgw0',
    databaseURL: 'https://eventus-dispatch-zjkgw0-default-rtdb.firebaseio.com',
    storageBucket: 'eventus-dispatch-zjkgw0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCxTzaPZ69_Y8acSlYjy5aoCK5cpa17sis',
    appId: '1:806081485924:ios:e7c10f3d2aafa49f435371',
    messagingSenderId: '806081485924',
    projectId: 'eventus-dispatch-zjkgw0',
    databaseURL: 'https://eventus-dispatch-zjkgw0-default-rtdb.firebaseio.com',
    storageBucket: 'eventus-dispatch-zjkgw0.firebasestorage.app',
    androidClientId:
        '806081485924-q3kpdk799rgc8ij7dt1plqiceve1n09g.apps.googleusercontent.com',
    iosClientId:
        '806081485924-n12rsrtl015cbrv83dq3njhns9amd0as.apps.googleusercontent.com',
    iosBundleId: 'com.example.eventusinc',
  );
}
