import 'package:flutter/material.dart';

import '../../../utils/color.dart';
import '../../../utils/dimens.dart';
import '../../../widget/mytext.dart';

class ProfileStatItem extends StatelessWidget {
  const ProfileStatItem({
    super.key,
    required this.onTap,
    required this.count,
    required this.name,
  });

  final VoidCallback onTap;
  final String count;
  final String? name;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          MyText(
            color: white,
            text: count,
            textalign: TextAlign.start,
            fontsizeNormal: Dimens.textMedium,
            multilanguage: false,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          const SizedBox(width: 5),
          MyText(
            color: white,
            text: name ?? '',
            textalign: TextAlign.start,
            fontsizeNormal: Dimens.textMedium,
            multilanguage: true,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
        ],
      ),
    );
  }
}
