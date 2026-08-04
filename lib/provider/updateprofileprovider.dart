import '/model/loginmodel.dart';
import '/model/profilemodel.dart';
import '/model/successmodel.dart';
import '/utils/constant.dart';
import 'package:flutter/material.dart';
import '/webservice/apiservice.dart';

class UpdateprofileProvider extends ChangeNotifier {
  LoginModel updateProfileModel = LoginModel();
  SuccessModel successModel = SuccessModel();
  ProfileModel profileModel = ProfileModel();
  bool loading = false;
  bool isVerified = false;

  Future<void> getVerified() async {
    setVerified(true);
    successModel = await ApiService().sendVerificationRequest();
    setVerified(false);
  }

  Future<void> getProfile() async {
    profileModel = await ApiService().profile(Constant.userID ?? "");
    notifyListeners();
  }

  void setVerified(bool value) {
    isVerified = value;
    notifyListeners();
  }

  Future<void> getupdateprofile(
    String firebaseId,
    userName,
    fullName,
    email,
    countrycode,
    mobile,
    countryName,
    description,
    devicetype,
    devicetoken,
    image,
  ) async {
    loading = true;
    updateProfileModel = await ApiService().updateprofile(
      firebaseId,
      userName,
      fullName,
      email,
      countrycode,
      mobile,
      countryName,
      description,
      devicetype,
      devicetoken,
      image,
    );
    loading = false;
    notifyListeners();
  }

  void providerNotified() {
    notifyListeners();
  }

  void clearProvider() {
    updateProfileModel = LoginModel();
    successModel = SuccessModel();
    loading = false;
    isVerified = false;
  }
}
