import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Network image with a local asset placeholder while loading and on error.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
  });

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const ImagePlaceholder();
    }
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? progress,
      ) {
        return progress == null ? child : const ImagePlaceholder();
      },
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
        return const ImagePlaceholder();
      },
    );
  }
}

/// Shown instead of a product photo that is still loading or failed.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.appColors.imageBackground,
      child: Center(
        child: Image.asset(
          'assets/images/placeholder.png',
          width: 48,
          height: 48,
        ),
      ),
    );
  }
}
