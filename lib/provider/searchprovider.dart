import '/model/hastagmodel.dart';
import '/model/search_model.dart' as search;
import '/model/shortmodel.dart' as reelhastag;
import '/model/shortmodel.dart' as short;
import '/model/successmodel.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class SearchProvider extends ChangeNotifier {
  HasTagModel hasTagModel = HasTagModel();

  reelhastag.ShortModel shortModel = reelhastag.ShortModel();
  List<reelhastag.Result>? reelHastagList = [];
  bool loading = false, reelLoading = false, contentLoading = false;
  bool loadMore = false;
  bool contentLoadMore = false;
  String? hastagName = "", totalPost = "0", isSearch = "0";

  String selectedHashtagId = "";

  /* Firebase share content data */
  /* 1-Reels, 2-Story, 3-Feed, 4-Ads */

  int? pageIndex = 0;
  void setChanges(int index) {
    pageIndex = index;

    notifyListeners();
  }

  /* Search Type */

  String? searchType = "1";

  void setSearchType(String value) {
    searchType = value;
    notifyListeners();
  }

  void setIds(String id, String name) {
    // 🔁 toggle same hashtag
    if (selectedHashtagId == id) {
      selectedHashtagId = "";
      hastagName = "";
    } else {
      selectedHashtagId = id;
      hastagName = name;
    }
    notifyListeners();
  }

  void setSearch(dynamic value) {
    isSearch = value;
    notifyListeners();
  }

  bool searchloading = false;

  Future<void> getHastag() async {
    if ((hasTagModel.result != null && hasTagModel.result!.isNotEmpty)) {
      return;
    }
    loading = (hasTagModel.result == null || hasTagModel.result!.isEmpty)
        ? true
        : false;
    hasTagModel = await ApiService().hastageResponse();

    loading = false;
    notifyListeners();
  }

  Future<void> getReelHastag(dynamic pageNo) async {
    reelLoading = true;
    shortModel = await ApiService().hastageReelResponse(
      selectedHashtagId,
      pageNo,
    );

    if (shortModel.status == 200) {
      setPagination(
        shortModel.totalRows,
        shortModel.totalPage,
        shortModel.currentPage,
        shortModel.morePage,
      );

      if (shortModel.result != null && (shortModel.result?.length ?? 0) > 0) {
        totalPost = shortModel.totalRows.toString();
        for (var i = 0; i < (shortModel.result?.length ?? 0); i++) {
          reelHastagList?.add(shortModel.result?[i] ?? reelhastag.Result());
        }
        final Map<int, reelhastag.Result> postMap = {};
        reelHastagList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        reelHastagList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    reelLoading = false;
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

  /* Search Data APi */

  search.SearchModel searchModel = search.SearchModel();
  List<search.Result>? searchList = [];
  bool searchLoadMore = false;

  /* Search Pagination start */
  int? totalSearchRows, totalSearchPage, currentSearchPage;
  bool? isSearchMorePage;

  Future<void> getSearchReelHastag(dynamic name, type, pageNo) async {
    if (searchloading) return;

    searchloading = (pageNo.toString() == "1" && searchList!.isNotEmpty)
        ? false
        : true;
    searchModel = await ApiService().searchReelResponse(name, type, pageNo);

    if (searchModel.status == 200) {
      setSearchPagination(
        searchModel.totalRows,
        searchModel.totalPage,
        searchModel.currentPage,
        searchModel.morePage,
      );
      searchList ??= [];

      if (searchModel.result != null && searchModel.result!.isNotEmpty) {
        for (final item in searchModel.result!) {
          // ✅ NORMAL POST → prevent duplicate
          if (item.isAd == 0) {
            final alreadyExists = searchList!.any(
              (e) => e.id == item.id && e.isAd == 0,
            );

            if (!alreadyExists) {
              searchList!.add(item);
            }
          }
          // ✅ AD → add exactly as API sends
          else {
            searchList!.add(item);
          }
        }
      }

      setSearchLoadMore(false);
    }

    searchloading = false;
    notifyListeners();
  }

  void setSearchLoadMore(bool loadMore) {
    searchLoadMore = loadMore;
    notifyListeners();
  }

  void setSearchPagination(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    currentSearchPage = currentPage;
    totalSearchRows = totalRows;
    totalSearchPage = totalPage;
    isSearchMorePage = morePage;
    notifyListeners();
  }

  /* Reel list */
  short.ShortModel reelModel = short.ShortModel();
  int? contentTotalRows, contentTotalPage, contentCurrentPage;
  bool? isContentMorePage;
  List<short.Result>? shortVideoList = [];

  Future<void> getShortList(int pageNo) async {
    contentLoading = (pageNo.toString() == "1" && shortVideoList!.isNotEmpty)
        ? false
        : true;
    reelModel = await ApiService().shrotslist("1", pageNo, showAd: "0");
    if (reelModel.status == 200) {
      setContentPaginationData(
        reelModel.totalRows,
        reelModel.totalPage,
        reelModel.currentPage,
        reelModel.morePage,
      );
      if (reelModel.result != null && (reelModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (reelModel.result?.length ?? 0); i++) {
          shortVideoList?.add(reelModel.result?[i] ?? short.Result());
        }
        final Map<int, short.Result> postMap = {};
        shortVideoList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        shortVideoList = postMap.values.toList();
        setContentLoadMore(false);
      }
    }
    contentLoading = false;
    notifyListeners();
  }

  void setContentLoadMore(bool contentLoadMore) {
    this.contentLoadMore = contentLoadMore;
    notifyListeners();
  }

  void setContentPaginationData(
    int? contentTotalRows,
    int? contentTotalPage,
    int? contentCurrentPage,
    bool? contentMorePage,
  ) {
    this.contentTotalRows = contentTotalRows;
    this.contentTotalPage = contentTotalPage;
    this.contentCurrentPage = contentCurrentPage;
    isContentMorePage = contentMorePage;
    notifyListeners();
  }

  /* Book mark */
  SuccessModel successModel = SuccessModel();

  void searchClearData() {
    searchModel = search.SearchModel();
    searchloading = false;
    searchList = [];
    searchList?.clear();

    /* Search Pagination start */
    searchLoadMore = false;
    totalSearchRows;
    totalSearchPage;
    currentSearchPage;
    isSearchMorePage = false;
  }

  void clearContent() {
    totalPost = "0";
    shortModel = reelhastag.ShortModel();
    reelHastagList = [];
    reelHastagList?.clear();
    reelLoading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
  }

  void clearProvider() {
    hasTagModel = HasTagModel();
    hastagName = "";
    totalPost = "0";
    shortModel = reelhastag.ShortModel();
    reelHastagList = [];
    reelHastagList?.clear();
    reelLoading = false;
    loading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
    /* Reel */
    pageIndex = 0;
    selectedHashtagId = "";
    reelModel = short.ShortModel();
    contentTotalRows;
    contentTotalPage;
    contentCurrentPage;
    isContentMorePage;
    shortVideoList = [];
    shortVideoList?.clear();
    contentLoadMore = false;
    contentLoading = false;
    /* Search */
    searchType = "1";
    searchModel = search.SearchModel();
    searchloading = false;
    searchList = [];
    searchList?.clear();
    searchLoadMore = false;
    isSearch = "0";
    /* Search Pagination start */
    totalSearchRows;
    totalSearchPage;
    currentSearchPage;
    isSearchMorePage = false;
  }
}
