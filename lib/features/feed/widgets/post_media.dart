import 'package:flutter/material.dart';

import '../../../model/feedmodel.dart';
import '../../../utils/utils.dart';

class PostMedia extends StatelessWidget {
  const PostMedia({super.key, required this.post, required this.index, this.forceVideoAspectRatio = false});

  final Result post;
  final int index;
  final bool forceVideoAspectRatio;

  @override
  Widget build(BuildContext context) {
    if (post.feedContent?.isEmpty ?? true) return const SizedBox.shrink();
    final media = Utils.postContent(
      index: index,
      typeData: 'feed',
      description: post.description ?? '',
      feedListData: post.feedContent ?? [],
    );
    if (!forceVideoAspectRatio) return media;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRect(child: ColoredBox(color: Colors.black, child: Center(child: media))),
    );
  }
}
