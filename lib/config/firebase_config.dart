import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseConfig {
  // Web yapılandırması
  // Test kipinde anahtar bilerek geçersiz: sayfa yenilenince web SDK'sı
  // emülatöre geçmeden önce istek atabiliyor, bu istek gerçek projeye ulaşmasın.
  static const FirebaseOptions webOptions = FirebaseOptions(
    apiKey: useEmulator
        ? "emulator-only"
        : "AIzaSyByEPTiAdkUZonu8RZ4nn8Y9l0DAxQvSB0",
    authDomain: "randevups-852ad.firebaseapp.com",
    projectId: "randevups-852ad",
    storageBucket: "randevups-852ad.firebasestorage.app",
    messagingSenderId: "194399373985",
    appId: "1:194399373985:web:b99af6441f1fabd3487ee0",
    measurementId: "G-FVE3712QMX",
  );

  // iOS yapılandırması
  static const FirebaseOptions iosOptions = FirebaseOptions(
    apiKey: "AIzaSyBlk0mZ3W56vGXsTnQ-HqbMnx1nntemKnM",
    appId: "1:194399373985:ios:2adacdb960ac4328487ee0",
    messagingSenderId: "194399373985",
    projectId: "randevups-852ad",
    storageBucket: "randevups-852ad.firebasestorage.app",
    iosBundleId: "com.example.randeups",
  );

  // Android yapılandırması
  static const FirebaseOptions androidOptions = FirebaseOptions(
    apiKey: "AIzaSyByEPTiAdkUZonu8RZ4nn8Y9l0DAxQvSB0",
    appId: "1:194399373985:android:39f372543f777405487ee0",
    messagingSenderId: "194399373985",
    projectId: "randevups-852ad",
    storageBucket: "randevups-852ad.firebasestorage.app",
  );

  /// Yerel Firebase emülatörü: `--dart-define=USE_EMULATOR=true`
  static const bool useEmulator = bool.fromEnvironment('USE_EMULATOR');

  static Future<void> initializeFirebase() async {
    if (kIsWeb) {
      await Firebase.initializeApp(options: webOptions);
    } else {
      // Yerel yapılandırma dosyası (plist / google-services.json) varsa onu,
      // yoksa aşağıdaki seçenekleri kullan.
      try {
        await Firebase.initializeApp();
      } catch (_) {
        await Firebase.initializeApp(
          options: defaultTargetPlatform == TargetPlatform.android
              ? androidOptions
              : iosOptions,
        );
      }
    }
    if (useEmulator) {
      final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? '10.0.2.2'
          : '127.0.0.1';
      await FirebaseAuth.instance.useAuthEmulator(host, 9099);
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
    }
  }
}
