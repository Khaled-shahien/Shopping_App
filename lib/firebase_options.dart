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
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyBzFJPHEcLxg1x_IzCkTAyHh_ZUnjvCmic',
    appId: '1:1043621605690:web:b23de4134a8b16ea1ca003',
    messagingSenderId: '1043621605690',
    projectId: 'khaledshahien-shopping',
    authDomain: 'khaledshahien-shopping.firebaseapp.com',
    storageBucket: 'khaledshahien-shopping.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyARjK3Iz-GYiR4XgG71Cw_AyUFnY7mMj4o',
    appId: '1:1043621605690:android:20da94dbbcdf620a1ca003',
    messagingSenderId: '1043621605690',
    projectId: 'khaledshahien-shopping',
    storageBucket: 'khaledshahien-shopping.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCikE9JJhlKBuFSzWY8CgZBScQGSjT0HrM',
    appId: '1:1043621605690:ios:cb27b9915f8f6e451ca003',
    messagingSenderId: '1043621605690',
    projectId: 'khaledshahien-shopping',
    storageBucket: 'khaledshahien-shopping.firebasestorage.app',
    iosBundleId: 'com.example.projectNtiApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCikE9JJhlKBuFSzWY8CgZBScQGSjT0HrM',
    appId: '1:1043621605690:ios:cb27b9915f8f6e451ca003',
    messagingSenderId: '1043621605690',
    projectId: 'khaledshahien-shopping',
    storageBucket: 'khaledshahien-shopping.firebasestorage.app',
    iosBundleId: 'com.example.projectNtiApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBzFJPHEcLxg1x_IzCkTAyHh_ZUnjvCmic',
    appId: '1:1043621605690:web:c5c1092589987a171ca003',
    messagingSenderId: '1043621605690',
    projectId: 'khaledshahien-shopping',
    authDomain: 'khaledshahien-shopping.firebaseapp.com',
    storageBucket: 'khaledshahien-shopping.firebasestorage.app',
  );
}
