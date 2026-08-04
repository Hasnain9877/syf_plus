import '/model/addcommentmodel.dart';
import '/model/successmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import '/model/commentmodel.dart' as commentdata;

class CommentProvider extends ChangeNotifier {
  commentdata.CommentModel getcommentModel = commentdata.CommentModel();
  AddCommentModel addCommentModel = AddCommentModel();
  SuccessModel successModel = SuccessModel();

  /* Get Comment Field */
  int? totalRowsComment, totalPageComment, currentPageComment;
  bool? morePageComment;
  List<commentdata.Result>? commentList = [];
  bool commentloading = false, commentLoadmore = false;
  bool addcommentloading = false;

  int deleteItemIndex = 0;
  bool deletecommentLoading = false;

  int totalComment = 0;

  void setTotalCommet(int index) {
    totalComment = index;
    notifyListeners();
  }

  /* Replay comment data open */

  int isReplayCommet = 0;
  String isReplayCommetUserName = "";

  void setReplayComment(int index, String userName) {
    isReplayCommet = index;
    isReplayCommetUserName = userName;

    notifyListeners();
  }

  Future<void> getComment(
    dynamic videoid,
    pageNo,
    commentType,
    contentType,
  ) async {
    commentloading = true;
    if (commentType == "short" || commentType == "short_challenge") {
      getcommentModel = await ApiService().getcomment(
        videoid,
        contentType,
        pageNo,
      );
    } else {
      getcommentModel = await ApiService().getFeedComment(
        videoid,
        contentType,
        pageNo,
      );
    }
    if (getcommentModel.status == 200) {
      setCommentPaginationData(
        getcommentModel.totalRows,
        getcommentModel.totalPage,
        getcommentModel.currentPage,
        getcommentModel.morePage,
      );

      if (getcommentModel.result != null &&
          (getcommentModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (getcommentModel.result?.length ?? 0); i++) {
          commentList?.add(getcommentModel.result?[i] ?? commentdata.Result());
        }
        final Map<int, commentdata.Result> postMap = {};
        commentList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        commentList = postMap.values.toList();

        setCommentLoadMore(false);
      }
    }
    commentloading = false;
    notifyListeners();
  }

  void setCommentPaginationData(
    int? totalRowsComment,
    int? totalPageComment,
    int? currentPageComment,
    bool? morePageComment,
  ) {
    this.currentPageComment = currentPageComment;
    this.totalRowsComment = totalRowsComment;
    this.totalPageComment = totalPageComment;
    morePageComment = morePageComment;
    notifyListeners();
  }

  void setCommentLoadMore(bool commentLoadmore) {
    this.commentLoadmore = commentLoadmore;
    notifyListeners();
  }
  /* Replay comment api */

  Future<void> getAddcomment(
    dynamic position,
    contentid,
    comment,
    contentList,
    commentType,
    contentType,
  ) async {
    try {
      setSendingComment(true);

      // Call the API to add the comment
      if (commentType == "short" || commentType == "short_challenge") {
        addCommentModel = await ApiService().addcomment(
          contentid,
          comment,
          "",
          contentType,
        );
      } else {
        addCommentModel = await ApiService().addFeedComment(
          contentType,
          contentid,
          comment,
          "",
        );
      }
      if (addCommentModel.status == 200 && addCommentModel.result != null) {
        // Create a new comment object (if you have a specific model)
        final newComment = commentdata.Result(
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
        commentList?.insert(0, newComment);

        // Update the total comment count for the corresponding feed item

        contentList?[position].totalComment =
            (contentList?[position].totalComment ?? 0) + 1;
        printLog(
          "My Total Commment count ${contentList?[position].totalComment}",
        );

        notifyListeners();
        // Notify the UI about the changes
      }
    } finally {
      setSendingComment(false);
    }
  }

  void setSendingComment(dynamic isSending) {
    addcommentloading = isSending;
    notifyListeners();
  }

  /* Delete Comment And Delete Replay Comment */

  Future<void> getDeleteComment({
    dynamic commentid,
    postion,
    index,
    contentList,
    required commentType,
  }) async {
    deleteItemIndex = index;

    /* All list Data */
    setDeletePlaylistLoading(true);

    contentList?[postion].totalComment =
        (contentList?[postion].totalComment ?? 0) - 1;

    if (commentType == "short" || commentType == "short_challenge") {
      successModel = await ApiService().deleteComment(commentid);
    } else {
      successModel = await ApiService().deleteFeedComment(commentid);
    }

    commentList?.removeAt(index);
    setDeletePlaylistLoading(false);
  }

  void setDeletePlaylistLoading(dynamic isSending) {
    deletecommentLoading = isSending;
    notifyListeners();
  }

  void clearProvider() {
    isReplayCommet = 0;
    isReplayCommetUserName = "";
    getcommentModel = commentdata.CommentModel();
    addCommentModel = AddCommentModel();
    successModel = SuccessModel();

    addcommentloading = false;
    commentloading = false;
    deletecommentLoading = false;

    deleteItemIndex = 0;

    commentList = [];
    commentList?.clear();

    commentLoadmore = false;
    totalPageComment;
    totalRowsComment;
    currentPageComment;
    morePageComment;
  }
}
