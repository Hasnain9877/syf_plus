import '/model/getpagesmodel.dart';
import '/model/sociallinkmodel.dart';
import '/model/successmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class SettingProvider extends ChangeNotifier {
  SuccessModel updateprofileModel = SuccessModel();
  GetpagesModel getpagesModel = GetpagesModel();
  SocialLinkModel socialLinkModel = SocialLinkModel();
  SuccessModel successModel = SuccessModel();
  bool loading = false;
  String isUserpanelType = "on";
  bool isActive = true;
  int isActiveType = 1;
  bool isPasswordVisible = false;

  Future<void> getPages() async {
    loading = true;
    getpagesModel = await ApiService().getPages();
    loading = false;
    notifyListeners();
  }

  Future<void> getSocialLink() async {
    loading = true;
    socialLinkModel = await ApiService().getSocialLink();
    loading = false;
    notifyListeners();
  }

  Future<void> getLogout() async {
    successModel = await ApiService().logout();
    notifyListeners();
  }

  void selectUserPanel(String userpanelType, bool active) {
    isUserpanelType = userpanelType;
    isActive = active;
    if (userpanelType == "on") {
      isActiveType = 1;
    } else {
      isActiveType = 0;
    }
    notifyListeners();
  }

  void providerNoti() {
    notifyListeners();
  }

  /* Language chaneg */
  String languageValue = 'English', valueSe = 'en';
  void selecteLanguage(dynamic value, nameLanguage) {
    languageValue = nameLanguage;
    valueSe = value;
    printLog("My Language name isn $languageValue");
    printLog("My Language name is IDSjgk $valueSe");
    notifyListeners();
  }

  /* Delete Account api */
  Future<void> getDeleteAccount() async {
    successModel = await ApiService().deleteAccountResponse();
    notifyListeners();
  }

  void passwordHideShow() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  void clearUserPanel() {
    updateprofileModel = SuccessModel();
    isUserpanelType = "on";
    isActive = true;
    isActiveType = 1;
  }

  void clearProvider() {
    updateprofileModel = SuccessModel();

    languageValue = 'English';
    valueSe = 'en';
  }
}
