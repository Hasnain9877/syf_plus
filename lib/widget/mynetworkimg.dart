import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '/widget/myimage.dart';
import '../core/performance/adaptive_performance.dart';

class MyNetworkImage extends StatelessWidget {
  final String? imagePath;
  final double? height, width, radius;
  final dynamic fit;
  final bool? islandscap, isPagesIcon;
  final Color? color;

  const MyNetworkImage({
    super.key,
    required this.imagePath,
    this.fit,
    this.radius,
    this.islandscap,
    this.isPagesIcon,
    this.height,
    this.color,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.of(context).devicePixelRatio;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? 0.0),
      child: CachedNetworkImage(
        imageUrl: imagePath ?? "",
        fit: fit,
        width: width,
        height: height,
        memCacheWidth: width != null
            ? AdaptivePerformance.instance.scaledCacheDimension(width!, dpr)
            : null,
        memCacheHeight: height != null
            ? AdaptivePerformance.instance.scaledCacheDimension(height!, dpr)
            : null,
        fadeInDuration: const Duration(milliseconds: 150),
        fadeOutDuration: const Duration(milliseconds: 150),
        color: color,
        placeholder: (context, url) {
          return MyImage(
            width: width,
            height: height ?? 350,
            radius: radius,
            imagePath: "no_image_port.png",
            fit: BoxFit.cover,
          );
        },
        errorWidget: (context, url, error) {
          return MyImage(
            width: width,
            height: height ?? 350,
            radius: radius,
            imagePath: "no_image_port.png",
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }
}
