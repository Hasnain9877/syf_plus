import 'package:flutter/material.dart';

import '../../../model/feedmodel.dart';
import '../../../utils/utils.dart';

class CommentsPreview extends StatelessWidget {
  const CommentsPreview({super.key, required this.post});

  final Result post;

  @override
  Widget build(BuildContext context) {
    return Utils.friendsImage(
      friendsImages: post.friends?.toString() ?? '',
      friendsLike: post.friendsLike?.toString() ?? '',
    );
  }
}
