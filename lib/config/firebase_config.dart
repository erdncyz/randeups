import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseConfig {
  // Web yapılandırması
  static const FirebaseOptions webOptions = FirebaseOptions(
    apiKey: "AIzaSyByEPTiAdkUZonu8RZ4nn8Y9l0DAxQvSB0",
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
    appId: "1:194399373985:android:YOUR_ANDROID_APP_ID", // Firebase Console'dan Android appId'yi buraya ekleyin
    messagingSenderId: "194399373985",
    projectId: "randevups-852ad",
    storageBucket: "randevups-852ad.firebasestorage.app",
  );

  static Future<void> initializeFirebase() async {
    try {
      FirebaseOptions? options;
      
      if (kIsWeb) {
        options = webOptions;
        await Firebase.initializeApp(options: options);
      } else if (Platform.isIOS) {
        // iOS için önce GoogleService-Info.plist dosyasını kullanmayı dene
        // Eğer bu başarısız olursa manuel yapılandırmaya geç
        try {
          // GoogleService-Info.plist dosyası varsa otomatik yüklenir
          await Firebase.initializeApp();
          print('Firebase initialized successfully for iOS using GoogleService-Info.plist');
        } catch (e) {
          // GoogleService-Info.plist yoksa veya hata varsa manuel yapılandırma kullan
          print('Firebase initialization with GoogleService-Info.plist failed: $e');
          print('Using manual iOS configuration');
          options = iosOptions;
          await Firebase.initializeApp(options: options);
          print('Firebase initialized successfully for iOS using manual configuration');
        }
      } else if (Platform.isAndroid) {
        // Android için google-services.json dosyası varsa otomatik yüklenir
        // Yoksa manuel yapılandırma kullanılır
        try {
          // Önce varsayılan yapılandırmayı dene (google-services.json varsa)
          await Firebase.initializeApp();
        } catch (e) {
          // google-services.json yoksa manuel yapılandırma kullan
          print('google-services.json not found, using manual configuration');
          options = androidOptions;
          await Firebase.initializeApp(options: options);
        }
      } else {
        // Diğer platformlar için varsayılan yapılandırma
        await Firebase.initializeApp();
      }
    } catch (e) {
      print('Firebase initialization error: $e');
      rethrow;
    }
  }
}
