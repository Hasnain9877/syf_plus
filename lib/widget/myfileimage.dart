import 'dart:io';
import 'package:flutter/material.dart';

import 'myimage.dart';

class MyFileImage extends StatelessWidget {
  final double? height;
  final double? width;
  final String? imagePath;
  final Color? color;
  final dynamic fit;
  final bool? withShaderMask;
  final double? radius;

  const MyFileImage({
    super.key,
    this.radius,
    this.width,
    this.height,
    required this.imagePath,
    this.color,
    this.fit,
    this.withShaderMask,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? 0.0),
      child: Image.file(
        File(imagePath ?? ""),
        height: height,
        color: color,
        width: width,
        fit: fit,
        errorBuilder: (context, url, error) {
          return MyImage(
            width: width,
            height: height,
            radius: radius,
            imagePath: "no_image_port.png",
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }
}
