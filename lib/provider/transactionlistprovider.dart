import '/model/cointransactionlistmodel.dart' as coin;
import '/model/transactionlistmodel.dart' as package;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class TransactionListProvider extends ChangeNotifier {
  package.TransactionListModel transactionListModel =
      package.TransactionListModel();
  List<package.Result>? histroyList = [];

  /* Coin Transaction */
  coin.CoinTransactionListModel coinTransactionListModel =
      coin.CoinTransactionListModel();
  List<coin.Result>? coinHistroy = [];

  bool loading = false;
  bool loadMore = false;
  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  } /*  Pagination start */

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

  Future<void> getTransaction(dynamic pageNo) async {
    loading = true;
    transactionListModel = await ApiService().transcationResponse(pageNo);
    if (transactionListModel.status == 200) {
      setPagination(
        transactionListModel.totalRows,
        transactionListModel.totalPage,
        transactionListModel.currentPage,
        transactionListModel.morePage,
      );
      if (transactionListModel.result != null &&
          (transactionListModel.result?.length ?? 0) > 0) {
        if (transactionListModel.result != null &&
            (transactionListModel.result?.length ?? 0) > 0) {
          for (var i = 0; i < (transactionListModel.result?.length ?? 0); i++) {
            histroyList?.add(
              transactionListModel.result?[i] ?? package.Result(),
            );
          }
          final Map<int, package.Result> postMap = {};
          histroyList?.forEach((item) {
            postMap[item.id ?? 0] = item;
          });
          histroyList = postMap.values.toList();
          setLoadMore(false);
        }
      }
    }
    loading = false;
    notifyListeners();
  }

  /* Coin Transaction */
  Future<void> getCoinTransaction(dynamic pageNo) async {
    loading = true;
    coinTransactionListModel = await ApiService().coinTranscationResponse(
      pageNo,
    );
    if (coinTransactionListModel.status == 200) {
      setPagination(
        coinTransactionListModel.totalRows,
        coinTransactionListModel.totalPage,
        coinTransactionListModel.currentPage,
        coinTransactionListModel.morePage,
      );
      if (coinTransactionListModel.result != null &&
          (coinTransactionListModel.result?.length ?? 0) > 0) {
        if (coinTransactionListModel.result != null &&
            (coinTransactionListModel.result?.length ?? 0) > 0) {
          for (
            var i = 0;
            i < (coinTransactionListModel.result?.length ?? 0);
            i++
          ) {
            coinHistroy?.add(
              coinTransactionListModel.result?[i] ?? coin.Result(),
            );
          }
          final Map<int, coin.Result> postMap = {};
          coinHistroy?.forEach((item) {
            postMap[item.id ?? 0] = item;
          });
          coinHistroy = postMap.values.toList();
          setLoadMore(false);
        }
      }
    }
    loading = false;
    notifyListeners();
  }

  void clearProvider() {
    transactionListModel = package.TransactionListModel();
    histroyList = [];
    histroyList?.clear();
    coinTransactionListModel = coin.CoinTransactionListModel();
    coinHistroy = [];
    coinHistroy?.clear();
    loading = false;

    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
  }
}
