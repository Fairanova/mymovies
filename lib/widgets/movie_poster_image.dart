import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

class MoviePosterImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? errorChild;

  const MoviePosterImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorChild,
  });

  Widget _box({Widget? child}) {
    return Container(width: width, height: height, color: AppTheme.cardColor, child: child);
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _box(child: errorChild);
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => _box(),
      errorWidget: (_, __, ___) => _box(child: errorChild),
    );
  }
}
