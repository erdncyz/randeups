import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  // Test Ad Unit IDs - Use these for testing
  static const String _androidBannerAdUnitIdTest =
      'ca-app-pub-3940256099942544/9214589741';

  // Initialize AdMob
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  // Get Banner Ad Unit ID
  String get bannerAdUnitId {
    // For testing, always use test IDs
    if (Platform.isAndroid) {
      return _androidBannerAdUnitIdTest; // Test Android ID kullanılıyor
    }

    throw UnsupportedError('Unsupported platform');
  }

  // Create Banner Ad
  BannerAd createBannerAd({
    required AdSize adSize,
    required BannerAdListener listener,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: listener,
    );
  }

  // Dispose resources
  void dispose() {
    // Clean up any resources if needed
  }
}
