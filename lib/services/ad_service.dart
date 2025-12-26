import 'package:flutter/foundation.dart' show kIsWeb;

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  // Test Ad Unit IDs - Use these for testing
  static const String _androidBannerAdUnitIdTest =
      'ca-app-pub-3940256099942544/9214589741';

  // Check if ads are supported on current platform
  static bool get isSupported => !kIsWeb;

  // Initialize AdMob (only on supported platforms)
  static Future<void> initialize() async {
    if (!isSupported) {
      print('AdMob is not supported on web platform');
      return;
    }
    
    // On web, do nothing
    // On mobile, google_mobile_ads will be initialized by the plugin
    print('AdMob initialization skipped for web');
  }

  // Get Banner Ad Unit ID
  String get bannerAdUnitId {
    if (!isSupported) {
      return ''; // Return empty string on web
    }
    
    // For testing, always use test IDs
    return _androidBannerAdUnitIdTest;
  }

  // Create Banner Ad (returns null on web)
  dynamic createBannerAd({
    required dynamic adSize,
    required dynamic listener,
  }) {
    // Always return null - ads not supported on web
    return null;
  }

  // Dispose resources
  void dispose() {
    // Clean up any resources if needed
  }
}
