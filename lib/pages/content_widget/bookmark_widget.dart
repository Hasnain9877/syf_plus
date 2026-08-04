import 'package:flutter/material.dart';
import 'package:iconify_flutter/icons/mdi.dart';
import 'package:provider/provider.dart';

import '../../provider/bookmark_widget_provider.dart';
import '../../utils/color.dart';
import '../../utils/utils.dart';

class BookmarkWidget extends StatefulWidget {
  final String? screenType, type, contentId;
  final double? size;

  final EdgeInsets? padding;
  final int? isUserLike;
  const BookmarkWidget({
    super.key,
    required this.isUserLike,
    this.contentId,
    this.padding,
    this.screenType,
    this.type,
    this.size,
  });

  @override
  State<BookmarkWidget> createState() => _BookmarkWidgetState();
}

class _BookmarkWidgetState extends State<BookmarkWidget> {
  late BookmarkWidgetProvider bookmarkCourseBookProvider;
  @override
  void initState() {
    super.initState();

    bookmarkCourseBookProvider = Provider.of<BookmarkWidgetProvider>(
      context,
      listen: false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookmarkCourseBookProvider.setInitialLikeData(
        type: widget.type ?? "",
        contentId: widget.contentId ?? "",
        isLiked: widget.isUserLike == 1,
      );
    });
  }

  @override
  void dispose() {
    bookmarkCourseBookProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<BookmarkWidgetProvider, bool>(
      selector: (context, provider) {
        final key = provider.bookmarkKey(
          type: widget.type ?? "",
          contentId: widget.contentId ?? "",
        );

        return provider.getBookmark(key) || (widget.isUserLike == 1);
      },
      builder: (context, isSaved, child) {
        return Utils.iconWithCount(
          size: widget.size ?? 20,
          showText: false,
          iconColor: white,
          iconPath: isSaved ? Mdi.bookmark : Mdi.bookmark_outline,
          count: Utils.kmbGenerator(20),
          onTap: () async {
            if (Utils.checkLoginUser(context)) {
              context.read<BookmarkWidgetProvider>().toggleBookmark(
                type: widget.type ?? "",
                contentId: widget.contentId ?? "",
              );
            }
          },
        );
      },
    );
  }
}
