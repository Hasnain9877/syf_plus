import '../../../feed/feedprovider.dart';
import '../../../utils/constant.dart';

/// Coordinates feed-related loading while keeping pagination policy out of UI.
class FeedService {
  const FeedService(this._provider);

  final FeedProvider _provider;

  Future<void> loadInitial() async {
    await Future.wait([
      fetchFeed(0),
      fetchStories(0),
      fetchSuggestions(0),
      fetchSuggestedReels(0),
    ]);
  }

  Future<void> refresh() async {
    _provider.clearProvider();
    await loadInitial();
  }

  Future<void> fetchFeed(int? currentPage) async {
    if (_provider.feedPostList?.isNotEmpty == true && currentPage == 0) return;
    await _provider.getAllFeed((currentPage ?? 0) + 1);
  }

  Future<void> fetchStories(int? currentPage) async {
    if (_provider.storyList?.isNotEmpty == true && currentPage == 0) return;
    await _provider.getStory((currentPage ?? 0) + 1);
  }

  Future<void> fetchSuggestions(int? currentPage) async {
    if (_provider.suggestionUserList?.isNotEmpty == true && currentPage == 0) {
      return;
    }
    if (Constant.userID != null) {
      await _provider.getSuggestion((currentPage ?? 0) + 1);
    }
  }

  Future<void> fetchSuggestedReels(int? currentPage) async {
    if (_provider.shortVideoList?.isNotEmpty == true && currentPage == 0) {
      return;
    }
    if (Constant.userID != null) {
      await _provider.getShortList((currentPage ?? 0) + 1);
    }
  }
}
