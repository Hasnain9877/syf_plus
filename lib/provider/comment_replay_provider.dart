import '/model/commentmodel.dart' as replaycomment;
import '/model/addcommentmodel.dart';
import '/model/successmodel.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class CommentReplayProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();
  replaycomment.CommentModel replayCommentModel = replaycomment.CommentModel();
  AddCommentModel addCommentModel = AddCommentModel();

  int? totalRowsReplayComment, totalPageReplayComment, currentPageReplayComment;
  bool? morePageReplayComment;
  List<replaycomment.Result>? replaycommentList = [];
  bool replayCommentloadmore = false, replaycommentloding = false;
  bool addreplaycommentloading = false;

  int deleteItemIndex = 0;
  bool deletecommentLoading = false;

  Future<void> getReplayComment(dynamic commentid, pageNo, contentType) async {
    replaycommentloding = true;
    if (contentType == "short") {
      replayCommentModel = await ApiService().replayComment(commentid, pageNo);
    } else {
      replayCommentModel = await ApiService().replayFeedComment(
        commentid,
        pageNo,
      );
    }
    if (replayCommentModel.status == 200) {
      setReplayCommentPaginationData(
        replayCommentModel.totalRows,
        replayCommentModel.totalPage,
        replayCommentModel.currentPage,
        replayCommentModel.morePage,
      );
      if (replayCommentModel.result != null &&
          (replayCommentModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (replayCommentModel.result?.length ?? 0); i++) {
          replaycommentList?.add(
            replayCommentModel.result?[i] ?? replaycomment.Result(),
          );
        }
        final Map<int, replaycomment.Result> postMap = {};
        replaycommentList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        replaycommentList = postMap.values.toList();

        setReplayCommentLoadMore(false);
      }
    }
    replaycommentloding = false;
    notifyListeners();
  }

  void setReplayCommentPaginationData(
    int? totalRowsReplayComment,
    int? totalPageReplayComment,
    int? currentPageReplayComment,
    bool? morePageReplayComment,
  ) {
    this.currentPageReplayComment = currentPageReplayComment;
    this.totalRowsReplayComment = totalRowsReplayComment;
    this.totalPageReplayComment = totalPageReplayComment;
    morePageReplayComment = morePageReplayComment;
    notifyListeners();
  }

  void setReplayCommentLoadMore(dynamic replayCommentloadmore) {
    this.replayCommentloadmore = replayCommentloadmore;
    notifyListeners();
  }

  Future<void> getaddReplayComment(
    dynamic position,
    contentid,
    comment,
    commentid,
    commentType,
    contentType,
  ) async {
    try {
      setSendingReplayComment(true);
      if (commentType == "short") {
        addCommentModel = await ApiService().addcomment(
          contentid,
          comment,
          commentid,
          contentType,
        );
      } else {
        addCommentModel = await ApiService().addFeedComment(
          contentType,
          contentid,
          comment,
          commentid,
        );
      }
      if (addCommentModel.status == 200 && addCommentModel.result != null) {
        // Create a new comment object (if you have a specific model)
        final newComment = replaycomment.Result(
          id: addCommentModel.result?[0].id?.toInt() ?? 0,
          comment: addCommentModel.result?[0].comment ?? "",
          userId: addCommentModel.result?[0].userId ?? 0,
          createdAt: addCommentModel.result?[0].createdAt ?? "",
          image: addCommentModel.result?[0].image ?? "",
          userName: addCommentModel.result?[0].userName ?? "",
          commentId: addCommentModel.result?[0].commentId?.toInt() ?? 0,
          contentId: addCommentModel.result?[0].contentId?.toInt() ?? 0,
          contentType: addCommentModel.result?[0].contentType?.toInt() ?? 0,
          email: addCommentModel.result?[0].email ?? "",
          fullName: addCommentModel.result?[0].fullName ?? "",
          isReply: addCommentModel.result?[0].isReply?.toInt() ?? 0,
          totalReply: addCommentModel.result?[0].totalReply?.toInt() ?? 0,
          status: addCommentModel.result?[0].status?.toInt() ?? 0,
          updatedAt: addCommentModel.result?[0].updatedAt ?? "",
        );

        // Add the new comment to the beginning of the comment list
        replaycommentList?.insert(0, newComment);

        // Update the total comment count for the corresponding feed item
        replaycommentList?[position].totalReply =
            (replaycommentList?[position].totalReply ?? 0) + 1;

        // Notify the UI about the changes
        notifyListeners();
      }
    } finally {
      setSendingReplayComment(false);
    }
  }

  void setSendingReplayComment(dynamic isSending) {
    addreplaycommentloading = isSending;
    notifyListeners();
  }
  /* Delete Comment And Delete Replay Comment */

  Future<void> getDeleteComment({dynamic commentid, index, contentType}) async {
    deleteItemIndex = index;

    setDeletePlaylistLoading(true);
    if (contentType == 'short') {
      successModel = await ApiService().deleteComment(commentid);
    } else {
      successModel = await ApiService().deleteFeedComment(commentid);
    }
    setDeletePlaylistLoading(false);

    replaycommentList?.removeAt(index);
  }

  void setDeletePlaylistLoading(dynamic isSending) {
    deletecommentLoading = isSending;
    notifyListeners();
  }

  void clearProvider() {
    replayCommentModel = replaycomment.CommentModel();
    addCommentModel = AddCommentModel();
    successModel = SuccessModel();

    replaycommentloding = false;
    addreplaycommentloading = false;
    deletecommentLoading = false;

    deleteItemIndex = 0;

    replaycommentList = [];
    replaycommentList?.clear();

    totalRowsReplayComment;
    totalPageReplayComment;
    currentPageReplayComment;
    morePageReplayComment;
  }
}
