import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({super.key, this.onTap, this.isWhite = false});

  final VoidCallback? onTap;
  final bool isWhite;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: isWhite ? Colors.white : Colors.black,
        size: 20,
      ),
      onPressed: onTap ?? () => Get.back(),
    );
  }
}
