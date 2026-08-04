import '../webservice/apiservice.dart';
import '/model/successmodel.dart';
import 'package:flutter/widgets.dart';

class BookmarkWidgetProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();

  /// bookmark state
  Map<String, bool> _bookmark = {};

  /// loading state
  Set<String> _loadingKeys = {};

  String bookmarkKey({required String type, required String contentId}) {
    return "$type-$contentId";
  }

  bool getBookmark(String key) {
    return _bookmark[key] ?? false;
  }

  /// check if key exists
  bool hasBookmarkKey(String key) {
    return _bookmark.containsKey(key);
  }

  void setInitialLikeData({
    required String type,
    required String contentId,
    required bool isLiked,
  }) {
    final key = bookmarkKey(type: type, contentId: contentId);

    if (!_bookmark.containsKey(key)) {
      _bookmark[key] = isLiked;
    }
  }

  Future<void> toggleBookmark({
    required String type,
    required String contentId,
    Function(bool isBookmarked)? onBookmarkChanged,
  }) async {
    final key = bookmarkKey(type: type, contentId: contentId);

    if (_loadingKeys.contains(key)) return;

    _loadingKeys.add(key);

    final current = _bookmark[key] ?? false;

    /// optimistic update
    _bookmark[key] = !current;
    notifyListeners();

    try {
      final res = await ApiService().addBookmark(type, contentId);

      /// API says remove
      if (res.status == 400) {
        _bookmark[key] = false;
        onBookmarkChanged?.call(false);
      }

      /// API says add
      if (res.status == 200) {
        _bookmark[key] = true;
        onBookmarkChanged?.call(true);
      }

      notifyListeners();
    } catch (e) {
      /// revert on error
      _bookmark[key] = current;
      notifyListeners();
    }

    _loadingKeys.remove(key);
  }

  void clearProvider() {
    _bookmark = {};

    _loadingKeys = {};
    successModel = SuccessModel();
  }
}
