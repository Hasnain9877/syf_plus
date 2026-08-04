import 'package:flutter/material.dart';
import '/model/coinpackagemodel.dart';
import '/model/profilemodel.dart';
import '/model/cointransactionlistmodel.dart' as coin;
import '/utils/constant.dart';
import '/utils/sharedpre.dart';
import '/webservice/apiservice.dart';

/// Global source of truth for the user's spendable wallet balance.
/// It refreshes on app resume and de-duplicates concurrent refresh requests.
class WalletProvider extends ChangeNotifier with WidgetsBindingObserver {
  ProfileModel profileModel = ProfileModel();
  CoinPackageModel coinPackageModel = CoinPackageModel();
  coin.CoinTransactionListModel purchaseHistoryModel = coin.CoinTransactionListModel();
  List<coin.Result> purchaseHistory = <coin.Result>[];
  bool loading = false, coinLoading = false;
  bool _refreshing = false;
  DateTime? _lastRefresh;
  int _walletBalance = 0;

  WalletProvider() { WidgetsBinding.instance.addObserver(this); _restoreCachedBalance(); }

  Future<void> _restoreCachedBalance() async {
    final cached = await SharedPre().read('walletBalance');
    final value = int.tryParse(cached?.toString() ?? '');
    if (value != null && value >= 0) { _walletBalance = value; notifyListeners(); }
  }

  Future<void> refreshPurchaseHistory({bool reset = true}) async {
    try {
      purchaseHistoryModel = await ApiService().coinTranscationResponse(1);
      final rows = purchaseHistoryModel.result ?? <coin.Result>[];
      if (reset) purchaseHistory = <coin.Result>[];
      final byId = <int, coin.Result>{for (final item in [...purchaseHistory, ...rows]) item.id ?? 0: item};
      purchaseHistory = byId.values.toList();
      notifyListeners();
    } catch (_) {
      // Keep the last successful history visible when the network is unavailable.
    }
  }

  int get walletBalance => _walletBalance;
  bool get refreshing => _refreshing;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshWallet(force: true);
  }

  Future<void> getprofile(dynamic toUserId) async {
    loading = true; notifyListeners();
    profileModel = await ApiService().profile(toUserId);
    final result = profileModel.result;
    if (profileModel.status == 200 && result != null && result.isNotEmpty) {
      _walletBalance = result.first.walletBalance ?? 0;
      await SharedPre().save('walletBalance', _walletBalance.toString());
    }
    loading = false; _lastRefresh = DateTime.now(); notifyListeners();
  }

  Future<void> refreshWallet({bool force = false}) async {
    if (_refreshing || Constant.userID == null || Constant.userID!.isEmpty) return;
    if (!force && _lastRefresh != null && DateTime.now().difference(_lastRefresh!) < const Duration(seconds: 8)) return;
    _refreshing = true; notifyListeners();
    try {
      final balance = await ApiService().coinWalletBalance();
      _walletBalance = balance;
      if (profileModel.result?.isNotEmpty == true) profileModel.result!.first.walletBalance = balance;
      await SharedPre().save('walletBalance', balance.toString());
      _lastRefresh = DateTime.now();
    } finally { _refreshing = false; notifyListeners(); }
  }

  Future<void> getCoinPackage() async { coinLoading=true; notifyListeners(); coinPackageModel=await ApiService().coinPackageResponse(); coinLoading=false; notifyListeners(); }
  void setBalance(int value) { _walletBalance=value; notifyListeners(); }
  void clearProvider() { profileModel=ProfileModel(); coinPackageModel=CoinPackageModel(); purchaseHistoryModel=coin.CoinTransactionListModel(); purchaseHistory=<coin.Result>[]; loading=false; coinLoading=false; _walletBalance=0; notifyListeners(); }
  @override void dispose(){ WidgetsBinding.instance.removeObserver(this); super.dispose(); }
}
