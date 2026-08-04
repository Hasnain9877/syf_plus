import 'package:flutter/foundation.dart';

import '../utils/dimens.dart';
import '/widget/myimage.dart';
import 'package:flutter/material.dart';

import 'mytext.dart';

class NoData extends StatelessWidget {
  final String? title, subTitle;
  const NoData({super.key, this.title, this.subTitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MyImage(
            height: kIsWeb ? 400 : 250,
            width: kIsWeb ? 650 : 340,
            fit: BoxFit.fill,
            imagePath: "nodata.png",
          ),
          SizedBox(height: 10),
          MyText(
            color: Theme.of(context).colorScheme.surface,
            text: (title ?? "") != "" ? (title ?? "") : "data_not_found",
            fontsizeNormal: Dimens.textTitle,
            maxline: 2,
            multilanguage: true,
            overflow: TextOverflow.ellipsis,
            fontwaight: FontWeight.w600,
            textalign: TextAlign.center,
            fontstyle: FontStyle.normal,
          ),
          const SizedBox(height: 8),
          (subTitle ?? "") != ""
              ? MyText(
                  color: Theme.of(context).colorScheme.surface,
                  text: subTitle ?? "",
                  fontsizeNormal: Dimens.textMedium,
                  maxline: 5,
                  multilanguage: true,
                  overflow: TextOverflow.ellipsis,
                  fontwaight: FontWeight.w500,
                  textalign: TextAlign.center,
                  fontstyle: FontStyle.normal,
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
