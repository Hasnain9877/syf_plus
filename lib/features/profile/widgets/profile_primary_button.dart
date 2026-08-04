import 'package:flutter/material.dart';

import '../../../utils/color.dart';
import '../../../utils/dimens.dart';
import '../../../widget/mytext.dart';

class ProfilePrimaryButton extends StatelessWidget {
  const ProfilePrimaryButton({
    super.key,
    required this.onTap,
    required this.backgroundColor,
    this.label,
    this.icon,
  }) : assert(label != null || icon != null);

  final VoidCallback? onTap;
  final Color backgroundColor;
  final String? label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      focusColor: transparent,
      splashColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: icon != null
            ? Icon(icon, size: 20, color: white)
            : MyText(
                color: white,
                multilanguage: true,
                text: label ?? '',
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
      ),
    );
  }
}
