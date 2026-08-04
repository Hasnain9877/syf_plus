import 'package:flutter/material.dart';
import '../model/feedmodel.dart';
import '../webservice/apiservice.dart';

class VideoFeedProvider extends ChangeNotifier {
  final List<Result> videos = [];
  bool loading = false;
  bool loadingMore = false;
  int currentPage = 0;
  int totalPage = 1;

  Future<void> load({bool refresh = false}) async {
    if (loading || loadingMore) return;
    if (refresh) { videos.clear(); currentPage = 0; totalPage = 1; }
    if (currentPage >= totalPage && currentPage != 0) return;
    currentPage == 0 ? loading = true : loadingMore = true;
    notifyListeners();
    try {
      final model = await ApiService().getVideoFeed(currentPage + 1);
      if (model.status == 200) {
        currentPage = model.currentPage ?? currentPage + 1;
        totalPage = model.totalPage ?? currentPage;
        final incoming = model.result ?? <Result>[];
        for (final post in incoming) {
          final hasVideo = post.feedContent?.any((m) => m.contentType == 2 && (m.video?.isNotEmpty ?? false)) ?? false;
          if (hasVideo && !videos.any((e) => e.id == post.id)) videos.add(post);
        }
      }
    } finally { loading = false; loadingMore = false; notifyListeners(); }
  }
}
