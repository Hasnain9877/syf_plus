import 'dart:developer';
import '/model/storymodel.dart';
import '/model/successmodel.dart';
import '/model/user_highlight_content_model.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import 'package:story_view/story_view.dart';

class StoryProvider with ChangeNotifier {
  SuccessModel successModel = SuccessModel();
  SuccessModel likeDislikeModel = SuccessModel();

  /* ADD view API */
  Future<void> getAddView(dynamic type, contentId) async {
    successModel = await ApiService().addView(type, contentId);
  }

  Future<void> getLikeDislike(List<Story>? storyList, position) async {
    if ((storyList?[position].isLike ?? 0) == 0) {
      storyList?[position].isLike = 1;
      storyList?[position].totalLike = (storyList[position].totalLike ?? 0) + 1;
    } else {
      storyList?[position].isLike = 0;
      if ((storyList?[position].totalLike ?? 0) > 0) {
        storyList?[position].totalLike =
            (storyList[position].totalLike ?? 0) - 1;
      }
    }
    notifyListeners();
    successModel = await ApiService().addRemoveLikeDislike(
      "2",
      storyList?[position].id.toString() ?? "",
    );
  }

  /* Remove highlight api */
  Future<void> getRemoveHighlight(
    String highlightId,
    contentId,
    List<ContentDatum> contentList,
    position,
    StoryController reporterStoryController,
  ) async {
    contentList.removeAt(position);
    initializeHighLightStories(contentList, reporterStoryController);
    notifyListeners();
    successModel = await ApiService().removeUserHighlightContent(
      highlightId,
      contentId,
    );
  }

  /* Reporter */

  List<StoryItem> reporterStoryItems = [];

  void initializeReporterStories(
    List<Story> stories,
    StoryController reporterStoryController,
  ) {
    reporterStoryItems.clear(); // Clear existing stories if any
    for (var story in stories) {
      if ((story.contentType.toString()) == '1') {
        reporterStoryItems.add(
          StoryItem.pageImage(
            url: story.content ?? "",
            controller: reporterStoryController,
            imageFit: BoxFit.fill,
          ),
        );
      } else if ((story.contentType.toString()) == '2') {
        reporterStoryItems.add(
          StoryItem.pageVideo(
            story.content ?? "",
            controller: reporterStoryController,
          ),
        );
      } else {
        log("Invalid story type...");
      }
    }
    notifyListeners(); // Notify listeners to update the UI
  }

  /* HighLight content story  */
  void initializeHighLightStories(
    List<ContentDatum> stories,
    StoryController reporterStoryController,
  ) {
    reporterStoryItems.clear(); // Clear existing stories if any

    for (var story in stories) {
      if ((story.contentType.toString()) == '1') {
        reporterStoryItems.add(
          StoryItem.pageImage(
            url: story.image ?? "",
            controller: reporterStoryController,
            imageFit: BoxFit.fill,
          ),
        );
      } else if ((story.contentType.toString()) == '2') {
        reporterStoryItems.add(
          StoryItem.pageVideo(
            story.video ?? "",
            imageFit: BoxFit.fill,
            controller: reporterStoryController,
          ),
        );
      } else {
        log("Invalid story type...");
      }
    }
    notifyListeners(); // Notify listeners to update the UI
  }

  void providerNoti() {
    notifyListeners();
  }

  /* END */
  void clearProvider() {
    successModel = SuccessModel();
    likeDislikeModel = SuccessModel();

    reporterStoryItems.clear();
    reporterStoryItems = [];
  }
}
