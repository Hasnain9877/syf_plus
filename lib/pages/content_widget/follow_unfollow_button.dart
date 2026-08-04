import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/follow_unfollow_provider.dart';
import '../../utils/color.dart';
import '../../utils/dimens.dart';
import '../../utils/utils.dart';
import '../../widget/mytext.dart';

class FollowUnfollowButton extends StatefulWidget {
  final String? channelId, uiType;
  final dynamic dataList;
  final bool channelType;
  final double? radius;
  final int? isFollow, followers;

  const FollowUnfollowButton({
    super.key,
    required this.channelType,
    this.isFollow,
    this.followers,
    this.radius,
    this.channelId,
    this.uiType,
    this.dataList,
  });

  @override
  State<FollowUnfollowButton> createState() => _FollowUnfollowButtonState();
}

class _FollowUnfollowButtonState extends State<FollowUnfollowButton> {
  late FollowUnfollowProvider followUnfollowProvider;

  @override
  void initState() {
    super.initState();
    followUnfollowProvider = Provider.of<FollowUnfollowProvider>(
      context,
      listen: false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      followUnfollowProvider.setInitialData(
        channelId: widget.channelId.toString(),
        isFollow: widget.isFollow == 1,
        followers: widget.followers ?? 0,
        isChannel: widget.channelType,
      );
    });
  }

  @override
  void dispose() {
    followUnfollowProvider.clearProvider();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FollowUnfollowProvider>(
      builder: (context, followUnfollowProvider, child) {
        final isFollowing = followUnfollowProvider.isFollowing(
          widget.channelId ?? "",
        );

        return InkWell(
          focusColor: transparent,
          splashColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: () async {
            if (Utils.checkLoginUser(context)) {
              await followUnfollowProvider.followUnfollow(
                widget.channelId ?? "",
                widget.dataList,
                isChannel: widget.channelType,
              );
            }
          },
          child: widget.uiType == "profile"
              ? AnimatedContainer(
                  duration: Duration(milliseconds: 1000),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: MyText(
                    color: white,
                    text: isFollowing ? "unfollow" : "follow",
                    multilanguage: true,
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textTitle,
                    maxline: 1,
                    fontwaight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                )
              : widget.uiType == "profile_follow"
              ? AnimatedContainer(
                  duration: Duration(milliseconds: 2000),
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: MyText(
                    color: white,
                    text: isFollowing ? "following" : "follow",
                    multilanguage: true,
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textMedium,
                    maxline: 1,
                    fontwaight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                )
              : widget.uiType == "short"
              ? AnimatedContainer(
                  duration: Duration(milliseconds: 1000),
                  padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 1,
                      color: white,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    color: transparent,
                  ),
                  child: MyText(
                    color: white,
                    text: isFollowing ? "following" : "follow",

                    multilanguage: true,
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w600,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                )
              : widget.uiType == "short_ads"
              ? AnimatedContainer(
                  duration: Duration(milliseconds: 1000),
                  padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: colorPrimary,
                  ),
                  child: MyText(
                    color: white,
                    text: isFollowing ? "following" : "follow",
                    multilanguage: true,
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w600,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                )
              : AnimatedContainer(
                  duration: Duration(milliseconds: 1000),
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: blackFeed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: MyText(
                    color: white,
                    multilanguage: true,
                    text: isFollowing ? "following" : "follow",
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textMedium,
                    maxline: 1,
                    fontwaight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
        );
      },
    );
  }
}
