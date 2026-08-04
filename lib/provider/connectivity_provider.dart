import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '/utils/utils.dart';
import 'package:flutter/services.dart';

class ConnectivityProvider extends ChangeNotifier {
  // final flutterBGService = FlutterBackgroundService();
  List<ConnectivityResult> connectivityResult = [ConnectivityResult.none];
  bool isOnline = false, isBGSyncing = false;
  final Connectivity connectivity = Connectivity();

  Future<void> initConnectivity(BuildContext context) async {
    late List<ConnectivityResult> result;
    try {
      result = await connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      printLog('Couldn\'t check connectivity status ======> $e');
      result = connectivityResult;
    }
    if (context.mounted) {
      checkStatus(result);
    }
    connectivity.onConnectivityChanged.listen(checkStatus);
  }

  Future<void> checkStatus(List<ConnectivityResult> result) async {
    connectivityResult = result;
    for (final item in connectivityResult) {
      printLog('connectivityResult =======> ${item.name}');
    }
    isOnline = connectivityResult.any(
      (item) => item == ConnectivityResult.mobile ||
          item == ConnectivityResult.wifi ||
          item == ConnectivityResult.ethernet ||
          item == ConnectivityResult.other,
    );
    printLog('checkStatus isOnline =========> $isOnline');

    notifyListeners();

    /* Backgruond Service */
    // if (!isOnline) {
    //   flutterBGService.invoke("stopService");
    // }
    /* Backgruond Service */
  }

  Future<void> setBGSyncing({required bool isSyncing}) async {
    isBGSyncing = isSyncing;
    printLog("isBGSyncing =======> $isBGSyncing");
  }

  void clearProvider() {
    isBGSyncing = false;
  }
}
