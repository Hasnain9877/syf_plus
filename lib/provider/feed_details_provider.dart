import '../model/feedmodel.dart';
import 'package:flutter/material.dart';
import '../webservice/apiservice.dart';

class FeedDetailsProvider extends ChangeNotifier {
  FeedModel feedDetailsModel = FeedModel();
  bool loading = false;

  int? pageIndex = 0;
  void setChanges(int index) {
    pageIndex = index;

    notifyListeners();
  }

  Future<void> getFeedDetails(String feedId) async {
    loading = true;
    feedDetailsModel = await ApiService().feedDetailsResponse(feedId);
    loading = false;
    notifyListeners();
  }

  void clearProvider() {
    /* Get All Feed  */
    pageIndex = 0;
    feedDetailsModel = FeedModel();
    loading = false;
  }
}
