import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:readmore/readmore.dart';

import '../../../feed/feedprovider.dart';
import '../../../model/feedmodel.dart';
import '../../../utils/color.dart';
import '../../../utils/dimens.dart';
import '../../../utils/utils.dart';
import '../../../widget/mytext.dart';
import 'comments_preview.dart';
import 'post_actions.dart';
import 'post_header.dart';
import 'post_media.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.index,
    required this.feedProvider,
    required this.onProfileTap,
    required this.onReportTap,
    this.forceVideoAspectRatio = false,
  });

  final Result post;
  final int index;
  final FeedProvider feedProvider;
  final VoidCallback onProfileTap;
  final VoidCallback onReportTap;
  final bool forceVideoAspectRatio;

  @override
  Widget build(BuildContext context) {
    final hasMedia = post.feedContent?.isNotEmpty == true;
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PostHeader(
              post: post,
              onProfileTap: onProfileTap,
              onReportTap: onReportTap,
            ),
            PostMedia(post: post, index: index, forceVideoAspectRatio: forceVideoAspectRatio),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasMedia) ...[
                    PostActions(post: post, index: index, feedProvider: feedProvider),
                    CommentsPreview(post: post),
                  ],
                  const SizedBox(height: 10),
                  if (post.description?.isNotEmpty == true)
                    ReadMoreText(
                      post.description!,
                      moreStyle: GoogleFonts.inter(
                        fontSize: Dimens.textMedium,
                        color: gray,
                        fontWeight: FontWeight.w500,
                      ),
                      lessStyle: GoogleFonts.inter(
                        fontSize: Dimens.textMedium,
                        color: gray,
                        fontWeight: FontWeight.w500,
                      ),
                      style: GoogleFonts.lato(
                        fontSize: Dimens.textMedium,
                        color: white,
                        fontWeight: FontWeight.w400,
                      ),
                      trimCollapsedText: 'Read More',
                      trimExpandedText: 'Read Less',
                      trimMode: TrimMode.Line,
                      trimLines: 4,
                    ),
                  if (post.hastegs?.isNotEmpty == true)
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        for (final hashtag in post.hastegs!)
                          IntrinsicWidth(
                            child: MyText(
                              color: colorPrimary,
                              multilanguage: false,
                              text: '# ${hashtag.name ?? ''}',
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textMedium,
                              maxline: 10,
                              fontwaight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                      ],
                    ),
                  if (!hasMedia) ...[
                    const SizedBox(height: 10),
                    PostActions(post: post, index: index, feedProvider: feedProvider),
                    const SizedBox(height: 10),
                    CommentsPreview(post: post),
                  ],
                ],
              ),
            ),
          ],
        ),
        Utils.showGift(index: index),
      ],
    );
  }
}
