import 'package:flutter/material.dart';

/// Menampilkan thumbnail kursus dari URL jaringan (`http`/`https`) atau asset lokal
/// dengan fallback berwarna + ikon yang rapi.
class CourseThumbnail extends StatelessWidget {
  final String? thumbnailUrl;
  final String assetImage;
  final Color fallbackColor;
  final IconData fallbackIcon;
  final double? width;
  final double? height;
  final double iconSize;
  final String? fallbackLabel;
  final bool dimmed;

  const CourseThumbnail({
    super.key,
    this.thumbnailUrl,
    required this.assetImage,
    required this.fallbackColor,
    this.fallbackIcon = Icons.school_rounded,
    this.width,
    this.height,
    this.iconSize = 36,
    this.fallbackLabel,
    this.dimmed = false,
  });

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: dimmed ? fallbackColor.withValues(alpha: 0.65) : fallbackColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              fallbackIcon,
              size: iconSize,
              color: Colors.white,
            ),
            if (fallbackLabel != null && fallbackLabel!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  fallbackLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = thumbnailUrl?.trim() ?? '';
    final isNetwork = trimmedUrl.startsWith('http://') ||
        trimmedUrl.startsWith('https://');

    Widget child;
    if (isNetwork) {
      child = Image.network(
        trimmedUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    } else {
      final resolvedAsset =
          trimmedUrl.startsWith('assets/') ? trimmedUrl : assetImage;
      child = Image.asset(
        resolvedAsset,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    if (dimmed) {
      return Opacity(opacity: 0.65, child: child);
    }
    return child;
  }
}
