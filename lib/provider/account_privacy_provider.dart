import '/model/loginmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class AccountPrivacyProvider extends ChangeNotifier {
  bool isPrivate = false;
  late LoginModel updateProfileModel;

  void setPrivicy(bool isCh, devicetype, devicetoken) {
    isPrivate = isCh;
    notifyListeners();
    getPrivicy(isCh ? "1" : "0", devicetype, devicetoken);
  }

  Future<void> getPrivicy(String isPrivate, devicetype, devicetoken) async {
    updateProfileModel = await ApiService().accountPrivacyResponse(
      isPrivate,
      devicetype,
      devicetoken,
    );
    if (updateProfileModel.status == 200) {
      final upModel = updateProfileModel.result?[0];
      Utils.saveUserCreds(
        type: upModel?.type.toString(),
        userID: upModel?.id.toString(),
        firebaseId: upModel?.firebaseId.toString(),
        channelName: upModel?.userName.toString(),
        fullName: upModel?.fullName.toString(),
        email: upModel?.email.toString(),
        mobileNumber: upModel?.mobileNumber.toString(),
        countrycode: upModel?.countryCode.toString(),
        countryname: upModel?.countryName.toString(),
        image: upModel?.image.toString(),
        deviceType: upModel?.deviceType.toString(),
        deviceToken: upModel?.deviceToken.toString(),
        userIsBuy: upModel?.isBuy.toString(),
        walletBalance: upModel?.walletBalance.toString(),
        walletEarning: upModel?.walletEarning.toString(),
        isPrivate: upModel?.isPrivate.toString(),
        isVerified: upModel?.isVerified.toString(),
      );
    }
    notifyListeners();
  }

  void clearProvider() {
    isPrivate = false;
    updateProfileModel = LoginModel();
  }
}
