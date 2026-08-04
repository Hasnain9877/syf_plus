import 'package:flutter/material.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';

import '../../../feed/feedprovider.dart';
import '../../../model/feedmodel.dart';
import '../../../pages/content_widget/bookmark_widget.dart';
import '../../../pages/content_widget/like_widget.dart';
import '../../../provider/chatprovider.dart';
import '../../../provider/comment_provider.dart';
import '../../../provider/gift_provider.dart';
import '../../../utils/color.dart';
import '../../../utils/utils.dart';
import 'reaction_bar.dart';
import 'share_sheet.dart';
import '../../../pages/content_widget/repost_button.dart';

class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.post,
    required this.index,
    required this.feedProvider,
  });

  final Result post;
  final int index;
  final FeedProvider feedProvider;

  @override
  Widget build(BuildContext context) {
    return ReactionBar(
      actions: [
        if (post.isLike == 1)
          LikeWidget(
            uiType: 'feed',
            contentType: '1',
            apiType: 'feed_api',
            contentId: post.id?.toString() ?? '',
            isUserLike: post.isUserLike ?? 0,
            totalLike: post.totalLike ?? 0,
          ),
        if (post.isComment == 1)
          Consumer<CommentProvider>(
            builder: (context, _, _) => Utils.iconWithCount(
              size: 25,
              showText: true,
              iconColor: white,
              iconPath: Uil.comment_dots,
              count: Utils.kmbGenerator(post.totalComment ?? 0),
              onTap: () {
                final provider = Provider.of<CommentProvider>(context, listen: false);
                provider.clearProvider();
                Utils.commentSheet(
                  contentType: post.isAd == 0 ? '1' : '2',
                  context: context,
                  videoid: post.id?.toString() ?? '',
                  index: index,
                  commentType: 'feed',
                  shortVideoList: feedProvider.feedPostList ?? [],
                );
              },
            ),
          ),
        RepostButton(
          contentId: post.id?.toString() ?? '',
          contentType: '3',
          ownerUserId: post.userId?.toString() ?? '',
          initiallyReposted: post.isUserRepost == 1,
          initialCount: post.totalRepost ?? 0,
          size: 25,
        ),
        Consumer<ChatProvider>(
          builder: (context, chatProvider, _) => Utils.iconWithCount(
            size: 25,
            iconColor: white,
            showText: true,
            count: Utils.kmbGenerator(post.totalShare ?? 0),
            iconPath: Carbon.send_alt,
            onTap: () {
              if (Utils.checkLoginUser(context)) {
                ShareSheet.open(
                  context: context,
                  chatProvider: chatProvider,
                  feedProvider: feedProvider,
                  post: post,
                  index: index,
                );
              }
            },
          ),
        ),
        Utils.iconWithCount(
          size: 25,
          showText: false,
          iconColor: white,
          iconPath: Ri.gift_fill,
          count: Utils.kmbGenerator(20),
          onTap: () {
            final giftProvider = Provider.of<GiftProvider>(context, listen: false);
            Utils.moreBottomSheet(
              context: context,
              shortIndex: index,
              contentId: post.id?.toString() ?? '',
              contentType: '3',
              toUserId: post.userId?.toString() ?? '',
            );
            giftProvider
              ..clearProvider()
              ..getProfile()
              ..fetchGift(0);
          },
        ),
      ],
      trailing: BookmarkWidget(
        isUserLike: post.isBookmark ?? 0,
        contentId: post.id?.toString() ?? '',
        screenType: 'feed',
        type: '1',
      ),
    );
  }
}
