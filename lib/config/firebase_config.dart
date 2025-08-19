import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const FirebaseOptions firebaseOptions = FirebaseOptions(
    apiKey: "AIzaSyByEPTiAdkUZonu8RZ4nn8Y9l0DAxQvSB0",
    authDomain: "randevups-852ad.firebaseapp.com",
    projectId: "randevups-852ad",
    storageBucket: "randevups-852ad.firebasestorage.app",
    messagingSenderId: "194399373985",
    appId: "1:194399373985:web:b99af6441f1fabd3487ee0",
    measurementId: "G-FVE3712QMX",
  );

  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp(
      options: firebaseOptions,
    );
  }
}
