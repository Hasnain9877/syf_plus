import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../model/feedmodel.dart';
import '../../../pages/content_widget/follow_unfollow_button.dart';
import '../../../utils/color.dart';
import '../../../utils/constant.dart';
import '../../../utils/dimens.dart';
import '../../../utils/utils.dart';
import '../../../widget/mynetworkimg.dart';
import '../../../widget/mytext.dart';

class PostHeader extends StatelessWidget {
  const PostHeader({
    super.key,
    required this.post,
    required this.onProfileTap,
    required this.onReportTap,
  });

  final Result post;
  final VoidCallback onProfileTap;
  final VoidCallback onReportTap;

  @override
  Widget build(BuildContext context) {
    final image = post.profileImg?.toString() ?? '';
    final displayName = post.fullName?.isEmpty == false
        ? post.fullName!
        : post.userName?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: InkWell(
        hoverColor: transparent,
        splashColor: transparent,
        highlightColor: transparent,
        focusColor: transparent,
        onTap: onProfileTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          spacing: 12,
          children: [
            kIsWeb
                ? MyNetworkImage(
                    width: 35,
                    height: 35,
                    radius: 200,
                    fit: BoxFit.cover,
                    imagePath: image,
                  )
                : Utils.gradientBorder(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: MyNetworkImage(
                        width: 35,
                        height: 35,
                        radius: 200,
                        fit: BoxFit.cover,
                        imagePath: image,
                      ),
                    ),
                    width: 35,
                    height: 35,
                    radius: 200,
                  ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: MyText(
                          color: white,
                          multilanguage: false,
                          text: displayName,
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (post.isVerified == 1)
                        const Icon(Icons.verified, color: blue, size: 16),
                    ],
                  ),
                  MyText(
                    color: gray,
                    multilanguage: false,
                    text: Utils.timeAgoCustom(post.createdAt?.toString() ?? ''),
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ],
              ),
            ),
            if (Constant.userID != post.userId?.toString())
              Row(
                spacing: 10,
                children: [
                  FollowUnfollowButton(
                    channelType: false,
                    channelId: post.userId?.toString() ?? '',
                    dataList: post,
                    followers: 0,
                    isFollow: post.isFollow ?? 0,
                    uiType: 'feed',
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(50),
                    splashColor: transparent,
                    highlightColor: transparent,
                    hoverColor: transparent,
                    focusColor: transparent,
                    onTap: onReportTap,
                    child: const Icon(Icons.report_outlined, color: white, size: 22),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
