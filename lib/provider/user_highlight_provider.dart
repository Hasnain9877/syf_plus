import '/model/feedcontentmodel.dart' as content;
import '/model/successmodel.dart';
import '/model/user_highlight_content_model.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class UserHighlightProvider extends ChangeNotifier {
  content.FeedContentModel feedContentModel = content.FeedContentModel();
  SuccessModel successModel = SuccessModel();

  List<content.Result>? userFeedContentList = [];
  bool loading = false;
  bool isUpload = false;
  bool loadMore = false;

  /// Selected items list
  List<SelectedMedia> selectedList = [];

  /// Comma-separated IDs for API
  String get selectedIdString => selectedList.map((e) => e.id).join(',');

  /// Check if selected
  bool isSelected(String id) {
    return selectedList.any((e) => e.id == id);
  }

  /// Toggle select / unselect
  void toggleSelect({
    required String id,
    required String image,
    required String contentType,
  }) {
    final index = selectedList.indexWhere((e) => e.id == id);

    if (index != -1) {
      /// ❌ Unselect → remove
      selectedList.removeAt(index);
    } else {
      /// ✅ Select → add
      selectedList.add(
        SelectedMedia(id: id, image: image, contentType: contentType),
      );
    }

    notifyListeners();
  }

  void removeData(int index) {
    selectedList.removeAt(index);
    notifyListeners();
  }

  /// Prefill selectedList for edit page
  void setEditSelectedContent(List<ContentDatum> contentData) {
    selectedList.clear();

    for (var item in contentData) {
      selectedList.add(
        SelectedMedia(
          id: item.id.toString(),
          image: item.image ?? "",
          contentType: item.contentType.toString(),
        ),
      );
    }

    notifyListeners();
  }

  Future<void> getUserContent(int pageNo) async {
    loading = true;
    feedContentModel = await ApiService().userFeedContent(pageNo);
    if (feedContentModel.status == 200) {
      setPagination(
        feedContentModel.totalRows,
        feedContentModel.totalPage,
        feedContentModel.currentPage,
        feedContentModel.morePage,
      );
      if (feedContentModel.result != null &&
          (feedContentModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (feedContentModel.result?.length ?? 0); i++) {
          userFeedContentList?.add(
            feedContentModel.result?[i] ?? content.Result(),
          );
        }
        final Map<int, content.Result> postMap = {};
        userFeedContentList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        userFeedContentList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  /*  Pagination start */
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  void setPagination(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    isMorePage = morePage;
    notifyListeners();
  }

  /* Add highlight api */
  Future<void> addHighlight(String contentId, title) async {
    setUpload(true);
    successModel = await ApiService().addUpdateHighLight(contentId, title);
    setUpload(false);
  }

  /* Update */
  Future<void> updateHighlight(String contentId, title, highlightId) async {
    setUpload(true);
    successModel = await ApiService().addUpdateHighLight(
      contentId,
      title,
      highlightId: highlightId,
    );
    setUpload(false);
  }

  void setUpload(bool value) {
    isUpload = value;
    notifyListeners();
  }

  void clearProvider() {
    feedContentModel = content.FeedContentModel();
    userFeedContentList = [];
    userFeedContentList?.clear();
    loading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
    selectedList = [];
    selectedList.clear();
    selectedIdString;
    isUpload = false;
    successModel = SuccessModel();
  }
}

class SelectedMedia {
  final String id;
  final String image;
  final String contentType;

  SelectedMedia({
    required this.id,
    required this.image,
    required this.contentType,
  });
}
