import '../../utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/ion.dart';
import 'package:iconify_flutter/icons/mdi.dart';
import 'package:provider/provider.dart';

import '../../provider/like_unlike_provider.dart';
import '../../utils/color.dart';
import '../../utils/dimens.dart';
import '../../widget/mytext.dart';

class LikeWidget extends StatefulWidget {
  final int? isUserLike, totalLike;
  final String? apiType, contentId, contentType, uiType;

  const LikeWidget({
    super.key,
    required this.uiType,
    required this.contentType,
    required this.apiType,
    required this.contentId,
    required this.isUserLike,
    required this.totalLike,
  });

  @override
  State<LikeWidget> createState() => _LikeWidgetState();
}

class _LikeWidgetState extends State<LikeWidget> {
  late LikeUnlikeProvider likeUnlikeProvider;

  @override
  void initState() {
    super.initState();
    likeUnlikeProvider = Provider.of<LikeUnlikeProvider>(
      context,
      listen: false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      likeUnlikeProvider.setInitialLikeData(
        type: widget.contentType ?? "",
        contentId: widget.contentId ?? "",
        isLiked: widget.isUserLike == 1,
        totalLike: widget.totalLike ?? 0,
      );
    });
  }

  @override
  void dispose() {
    // likeUnlikeProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LikeUnlikeProvider>(
      builder: (context, likeUnlikeProvider, child) {
        final key = likeUnlikeProvider.likeKey(
          type: widget.contentType ?? "",
          contentId: widget.contentId ?? "",
        );

        final isLiked = likeUnlikeProvider.likeMap[key] ?? false;
        final totalLike =
            likeUnlikeProvider.likeCountMap[key] ?? widget.totalLike ?? 0;
        if (widget.uiType == "short") {
          return Column(
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            spacing: 4,
            children: [
              GestureDetector(
                onTap: () async {
                  if (Utils.checkLoginUser(context)) {
                    await likeUnlikeProvider.addLike(
                      type: widget.contentType ?? "",
                      apiType: widget.apiType ?? "",
                      contentId: widget.contentId ?? "",
                    );
                  }
                },
                child: Iconify(
                  isLiked ? Mdi.heart : Ion.md_heart_empty,
                  size: 32,
                  color: isLiked ? colorPrimary : white,
                ),
              ),
              MyText(
                color: white,
                text: Utils.kmbGenerator(totalLike),
                multilanguage: false,
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textMedium,
                maxline: 1,
                fontwaight: FontWeight.w600,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ],
          );
        } else {
          return Utils.iconWithCount(
            size: 24,
            showText: true,
            iconPath: isLiked ? Mdi.heart : Ion.md_heart_empty,
            iconColor: isLiked ? colorPrimary : white,
            count: Utils.kmbGenerator(totalLike),
            onTap: () async {
              if (Utils.checkLoginUser(context)) {
                await likeUnlikeProvider.addLike(
                  apiType: widget.apiType ?? "",
                  type: widget.contentType ?? "",
                  contentId: widget.contentId ?? "",
                );
              }
            },
          );
        }
      },
    );
  }
}
