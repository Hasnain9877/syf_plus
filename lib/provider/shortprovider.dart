import 'dart:async';

import '/model/shortmodel.dart' as short;
import '/webservice/apiservice.dart';
import '../services/offline_content_cache.dart';
import 'package:flutter/material.dart';

class ShortProvider extends ChangeNotifier {
  short.ShortModel shortModel = short.ShortModel();

  bool loading = false;

  /* All Short Field */
  List<short.Result>? shortVideoList = [];
  int? totalRows, totalPage, currentPage;
  bool? morePage;

  Future<void> getShortList(
    String type,
    dynamic pageNo, {
    latitude,
    longitude,
  }) async {
    final firstPage = pageNo.toString() == "1";

    if (firstPage && (shortVideoList?.isEmpty ?? true)) {
      final cached = await OfflineContentCache.loadReels(type: type);
      if (cached != null && (cached.result?.isNotEmpty ?? false)) {
        _applyModel(cached, replace: true);
        notifyListeners();
      }
    }

    loading = firstPage && (shortVideoList?.isNotEmpty ?? false) ? false : true;
    notifyListeners();

    try {
      final response = await ApiService().shrotslist(
        type,
        pageNo,
        latitude: latitude,
        longitude: longitude,
      );
      shortModel = response;
      if (response.status == 200) {
        _applyModel(response, replace: firstPage);
        if (firstPage) {
          await OfflineContentCache.saveReels(response, type: type);
        }
      }
    } catch (_) {
      // Keep cached/current reels visible when the connection is unavailable.
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _applyModel(short.ShortModel model, {required bool replace}) {
    setPaginationData(
      model.totalRows,
      model.totalPage,
      model.currentPage,
      model.morePage,
    );
    final incoming = model.result ?? const <short.Result>[];
    if (incoming.isEmpty) return;

    if (replace) shortVideoList = [];
    shortVideoList ??= [];
    shortVideoList!.addAll(incoming);
    final deduplicated = <int, short.Result>{};
    for (final item in shortVideoList!) {
      deduplicated[item.id ?? item.hashCode] = item;
    }
    shortVideoList = deduplicated.values.toList();
  }

  void setPaginationData(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    this.morePage = morePage;
    notifyListeners();
  }

  void providerNoti() {
    notifyListeners();
  }

  /* Clear Provider And Perticular Array */
  void clearProvider() {
    shortModel = short.ShortModel();
    loading = false;

    shortVideoList?.clear();
    shortVideoList = [];

    totalRows;
    totalPage;
    currentPage;
    morePage;
  }
}
