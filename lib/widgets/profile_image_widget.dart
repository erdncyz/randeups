import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'dart:typed_data';

/// Widget that displays profile images, supporting both URL and Base64 data URIs
class ProfileImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const ProfileImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  bool _isDataUri(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('data:image/');
  }

  Uint8List? _decodeDataUri(String dataUri) {
    try {
      // Format: data:image/jpeg;base64,/9j/4AAQSkZJRg...
      final base64String = dataUri.split(',')[1];
      return base64Decode(base64String);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return errorWidget ?? const SizedBox.shrink();
    }

    // Check if it's a data URI (Base64)
    if (_isDataUri(imageUrl)) {
      final imageBytes = _decodeDataUri(imageUrl!);
      if (imageBytes != null) {
        return Image.memory(
          imageBytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return errorWidget ?? const SizedBox.shrink();
          },
        );
      }
    }

    // Regular URL - use CachedNetworkImage
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,
      placeholder: placeholder != null
          ? (context, url) => placeholder!
          : null,
      errorWidget: errorWidget != null
          ? (context, url, error) => errorWidget!
          : null,
    );
  }
}

