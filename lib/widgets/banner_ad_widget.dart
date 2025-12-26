import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  final dynamic adSize;
  final EdgeInsets? margin;
  final bool showOnlyWhenLoaded;

  const BannerAdWidget({
    super.key,
    this.adSize,
    this.margin,
    this.showOnlyWhenLoaded = true,
  });

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  dynamic _bannerAd;
  bool _isAdLoaded = false;
  bool _isAdFailed = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    // Skip ad loading on web
    if (kIsWeb || !AdService.isSupported) {
      if (mounted) {
        setState(() {
          _isAdFailed = true;
        });
      }
      return;
    }

    // On mobile, this would load the ad
    // For now, just mark as failed since we're web-compatible
    if (mounted) {
      setState(() {
        _isAdFailed = true;
      });
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On web, always return empty widget
    if (kIsWeb || !AdService.isSupported) {
      return const SizedBox.shrink();
    }

    // Don't show anything if ad failed to load and showOnlyWhenLoaded is true
    if (widget.showOnlyWhenLoaded && (_isAdFailed || !_isAdLoaded)) {
      return const SizedBox.shrink();
    }

    // Show loading indicator while ad is loading
    if (!_isAdLoaded && !_isAdFailed) {
      return Container(
        margin: widget.margin,
        height: 50.0,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    // Show error message if ad failed to load and showOnlyWhenLoaded is false
    if (_isAdFailed && !widget.showOnlyWhenLoaded) {
      return Container(
        margin: widget.margin,
        height: 50.0,
        child: const Center(
          child: Text(
            'Reklam yüklenemedi',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
