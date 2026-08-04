import 'dart:async';

import 'package:flutter/material.dart';

import '../../../feed/feedprovider.dart';
import '../../../model/chatmodel/conversionmodel.dart';
import '../../../model/feedmodel.dart';
import '../../../provider/chatprovider.dart';
import '../../../utils/constant.dart';
import '../../../utils/utils.dart';

class ShareSheet {
  const ShareSheet._();

  static Future<List<ConversionModel>> open({
    required BuildContext context,
    required ChatProvider chatProvider,
    required FeedProvider feedProvider,
    required Result post,
    required int index,
  }) {
    chatProvider.clearProviderShare();
    final future = chatProvider.getConversation(Constant.firebaseId ?? '');

    final safePageIndex = post.feedContent?.isNotEmpty == true &&
            (feedProvider.pageIndex ?? 0) < (post.feedContent?.length ?? 0)
        ? feedProvider.pageIndex ?? 0
        : 0;
    final data = post.feedContent?.isNotEmpty == true
        ? post.feedContent![safePageIndex]
        : null;
    final url = post.feedContent?.isEmpty ?? true
        ? post.description ?? ''
        : data?.contentType == 1
            ? data?.image ?? ''
            : data?.video ?? '';
    final messageType = post.feedContent?.isEmpty ?? true
        ? TypeMessage.text
        : data?.contentType == 1
            ? TypeMessage.image
            : TypeMessage.video;

    Utils.showShareModelSheet(
      context: context,
      conversationFuture: future,
      contentId: post.id?.toString(),
      contentType: '3',
      url: url,
      messageType: messageType,
      videoThumb: data?.image ?? '',
      dataIndex: index,
      contentList: feedProvider.feedPostList ?? [],
      name: post.userName ?? '',
    );
    return future;
  }
}
