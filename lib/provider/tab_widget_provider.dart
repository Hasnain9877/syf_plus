import 'package:flutter/material.dart';

class TabWidgetProvider extends ChangeNotifier {
  bool isShow = false;

  void setShow(bool loading) {
    isShow = loading;
    notifyListeners();
  }

  int? tabValueIndex = 1;
  String? tabValueName = "discover";

  void setTabValue(int index, String name) {
    tabValueIndex = index;
    tabValueName = name;
    notifyListeners();
  }

  void clearProvider() {
    isShow = false;
    tabValueIndex = 1;
    tabValueName = "discover";
  }
}
