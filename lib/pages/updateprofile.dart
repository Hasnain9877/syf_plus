import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '/model/chatmodel/chatusermodel.dart';
import '/provider/profileprovider.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/sharedpre.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '/provider/updateprofileprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

class UpdateProfile extends StatefulWidget {
  const UpdateProfile({super.key});

  @override
  State<UpdateProfile> createState() => UpdateProfileState();
}

class UpdateProfileState extends State<UpdateProfile> {
  final ImagePicker picker = ImagePicker();
  SharedPre sharedPre = SharedPre();
  late UpdateprofileProvider updateprofileProvider;
  late ProfileProvider profileProvider;
  String countrycode = "", countryname = "";

  String? strDeviceType, strDeviceToken, firebaseId;
  File? pickedProfileFile;
  bool iseditimg = false;
  TextEditingController nameController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController numberController = TextEditingController();
  final FirebaseAuth auth = FirebaseAuth.instance;
  @override
  void initState() {
    super.initState();
    updateprofileProvider = Provider.of<UpdateprofileProvider>(
      context,
      listen: false,
    );
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    _getDeviceToken();
    getApi();
    getUserApi();
  }

  Future<void> _getDeviceToken() async {
    if (Platform.isAndroid) {
      strDeviceType = "1";
    } else {
      strDeviceType = "2";
    }
    strDeviceToken = OneSignal.User.pushSubscription.id;
  }

  Future<void> getUserApi() async {
    await updateprofileProvider.getProfile();
  }

  Future<void> getApi() async {
    await profileProvider.getprofile(context, Constant.userID);
    if (profileProvider.profileModel.status == 200) {
      firebaseId =
          profileProvider.profileModel.result?[0].firebaseId.toString() ?? "";
      descController.text =
          profileProvider.profileModel.result?[0].description.toString() ?? "";
      nameController.text =
          profileProvider.profileModel.result?[0].fullName.toString() ?? "";
      emailController.text =
          profileProvider.profileModel.result?[0].email.toString() ?? "";
      numberController.text =
          profileProvider.profileModel.result?[0].mobileNumber.toString() ?? "";
      userNameController.text =
          profileProvider.profileModel.result?[0].userName.toString() ?? "";
      countrycode =
          profileProvider.profileModel.result?[0].countryCode.toString() ?? "";
      countryname =
          profileProvider.profileModel.result?[0].countryName.toString() ?? "";
    }
  }

  @override
  void dispose() {
    updateprofileProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "editprofile", true),
      body: Consumer2<ProfileProvider, UpdateprofileProvider>(
        builder: (context, profileprovider, updateprofileProvider, child) {
          return Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        _buildImage(),
                        SizedBox(height: 30),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                          child: Column(
                            mainAxisAlignment: .start,
                            crossAxisAlignment: .start,
                            spacing: 10,
                            children: [
                              MyText(
                                color: white,
                                text: "full_name",
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                textalign: TextAlign.center,
                                fontstyle: FontStyle.normal,
                                multilanguage: true,
                              ),
                              myTextField(
                                nameController,
                                TextInputAction.next,
                                TextInputType.text,
                                "Enter the Full Name",
                                false,
                                Icons.person,
                              ),
                              const SizedBox(height: 10),
                              MyText(
                                color: white,
                                text: "username",
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                textalign: TextAlign.center,
                                fontstyle: FontStyle.normal,
                                multilanguage: true,
                              ),
                              myTextField(
                                userNameController,
                                TextInputAction.next,
                                TextInputType.text,
                                "Enter the User Name",
                                false,
                                Icons.person,
                              ),
                              const SizedBox(height: 10),
                              MyText(
                                color: white,
                                text: "email_address",
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                textalign: TextAlign.center,
                                fontstyle: FontStyle.normal,
                                multilanguage: true,
                              ),
                              myTextField(
                                emailController,
                                TextInputAction.next,
                                TextInputType.emailAddress,
                                "Enter the Email",
                                false,
                                Icons.email,
                              ),
                              const SizedBox(height: 10),
                              MyText(
                                color: white,
                                text: "mobile_number",
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                textalign: TextAlign.center,
                                fontstyle: FontStyle.normal,
                                multilanguage: true,
                              ),
                              myTextField(
                                numberController,
                                TextInputAction.next,
                                const TextInputType.numberWithOptions(
                                  signed: false,
                                  decimal: true,
                                ),
                                "26465654",
                                true,
                                null,
                              ),
                              const SizedBox(height: 10),
                              MyText(
                                color: white,
                                text: "bio",
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                textalign: TextAlign.center,
                                fontstyle: FontStyle.normal,
                                multilanguage: true,
                              ),
                              myTextField(
                                descController,
                                TextInputAction.newline,
                                TextInputType.multiline,
                                Locales.string(context, "enter_bio"),
                                false,
                                Icons.description,
                                maxLine: 6,
                                minLine: 3,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (profileProvider
                                .profileModel
                                .result?[0]
                                .isVerified ==
                            0)
                          Utils.buildGradLine(),
                        _account(),
                        if (profileProvider
                                .profileModel
                                .result?[0]
                                .isVerified ==
                            0)
                          Utils.buildGradLine(),
                        const SizedBox(height: 30),
                        InkWell(
                          onTap: () {
                            updateProfileApi();
                          },
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 500),
                            width: MediaQuery.of(context).size.width,
                            height: 45,
                            margin: EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              color: colorPrimary,
                            ),
                            child: MyText(
                              color: white,
                              text: "save",
                              multilanguage: true,
                              textalign: TextAlign.center,
                              fontsizeNormal: Dimens.textMedium,
                              maxline: 1,
                              fontwaight: FontWeight.w600,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  /* Account verfied button */
  Widget _account() {
    if ((updateprofileProvider.profileModel.result?[0].isVerified.toString() ??
                "0") ==
            "0" ||
        Constant.isVerified == "0") {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: .spaceBetween,
          spacing: 14,
          children: [
            MyText(
              color: white,
              text: "verified_account",
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            InkWell(
              splashColor: transparent,
              focusColor: transparent,
              highlightColor: transparent,
              hoverColor: transparent,
              onTap: () async {
                updateprofileProvider.setVerified(true);
                try {
                  await updateprofileProvider.getVerified();
                  if (!mounted) return;
                  if (updateprofileProvider.successModel.status == 200) {
                    updateprofileProvider.setVerified(false);
                    Utils.displaySuccessMotionToast(
                      context,
                      "success",
                      updateprofileProvider.successModel.message ?? "",
                      false,
                    );
                    updateprofileProvider.getProfile();
                  } else {
                    updateprofileProvider.setVerified(false);
                    Utils.displaySuccessMotionToast(
                      context,
                      "error",
                      updateprofileProvider.successModel.message ?? "",
                      false,
                    );
                  }
                } catch (e) {
                  updateprofileProvider.setVerified(false);
                  Utils.displaySuccessMotionToast(
                    context,
                    "error",
                    e.toString(),
                    false,
                  );
                }
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 600),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: blackFeed,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: updateprofileProvider.isVerified
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: white,
                          strokeWidth: 2,
                        ),
                      )
                    : MyText(
                        color: white,
                        text: "send",
                        multilanguage: true,
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 1,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
              ),
            ),
          ],
        ),
      );
    } else if ((updateprofileProvider.profileModel.result?[0].isVerified
                    .toString() ??
                "0") ==
            "2" ||
        Constant.isVerified == "2") {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .spaceBetween,
          spacing: 14,
          children: [
            MyText(
              color: white,
              text: "account_under",
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            MyText(
              color: white,
              text: "under_verify_desc",
              multilanguage: true,
              textalign: TextAlign.justify,
              fontsizeNormal: Dimens.textMedium,
              maxline: 3,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  /* User Image Picked */
  Widget _buildImage() {
    return Stack(
      children: [
        pickedProfileFile == null
            ? ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(200),
                child: MyNetworkImage(
                  width: 120,
                  height: 120,
                  imagePath:
                      profileProvider.profileModel.result?[0].image
                          .toString() ??
                      "",
                  fit: BoxFit.cover,
                ),
              )
            : Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: FileImage(pickedProfileFile ?? File('')),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            onTap: () {
              getFromGallery();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: white, shape: BoxShape.circle),
              child: FaIcon(
                FontAwesomeIcons.penToSquare,
                size: 16,
                color: colorPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Get from gallery
  Future<void> getFromGallery() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      pickedProfileFile = File(pickedFile.path);
      iseditimg = true;
      profileProvider.providerNotified();
    }
  }

  Widget myTextField(
    dynamic controller,
    textInputAction,
    keyboardType,
    labletext,
    isMobile,
    iconData, {
    maxLine,
    minLine,
  }) {
    return isMobile == false
        ? TextFormField(
            textAlign: TextAlign.left,
            obscureText: false,
            keyboardType: keyboardType,
            controller: controller,
            maxLines: maxLine,
            minLines: minLine,
            textInputAction: textInputAction,
            cursorColor: white,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontStyle: FontStyle.normal,
              color: white,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(iconData, size: 20, color: white),
              hintText: labletext,
              fillColor: black,
              filled: true,
              hintStyle: Utils.googleFontStyle(
                4,
                14,
                FontStyle.normal,
                white,
                FontWeight.w400,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
            ),
          )
        : IntlPhoneField(
            disableLengthCheck: true,
            textAlignVertical: TextAlignVertical.center,
            autovalidateMode: AutovalidateMode.disabled,
            controller: controller,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: Utils.googleFontStyle(
              4,
              16,
              FontStyle.normal,
              white,
              FontWeight.w500,
            ),
            showCountryFlag: false,
            showDropdownIcon: false,
            initialCountryCode:
                profileProvider.profileModel.result?[0].countryName == "" ||
                    profileProvider.profileModel.result?[0].countryName == null
                ? Constant.initialCountryName
                : profileProvider.profileModel.result?[0].countryName
                          .toString() ??
                      Constant.initialCountryName,
            dropdownTextStyle: Utils.googleFontStyle(
              4,
              16,
              FontStyle.normal,
              white,
              FontWeight.w500,
            ),
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            decoration: InputDecoration(
              hintText: labletext,
              fillColor: black,
              filled: true,
              hintStyle: Utils.googleFontStyle(
                4,
                14,
                FontStyle.normal,
                white,
                FontWeight.w400,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: gray,
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
            ),
            onChanged: (phone) {
              countryname = phone.countryISOCode;
              countrycode = phone.countryCode;
            },
            onCountryChanged: (country) {
              countryname = country.code.replaceAll('+', '');
              countrycode = "+${country.dialCode.toString()}";
            },
          );
  }

  Future<void> updateProfileApi() async {
    dynamic image;

    if (iseditimg == false) {
      image = File("");
    } else {
      image = pickedProfileFile!;
    }

    Utils.showProgress(context);

    try {
      await updateprofileProvider.getupdateprofile(
        firebaseId ?? "",
        userNameController.text,
        nameController.text,
        emailController.text,
        countrycode,
        numberController.text,
        countryname,
        descController.text,
        strDeviceType,
        strDeviceToken,
        image,
      );
      if (!mounted) return;

      if (updateprofileProvider.updateProfileModel.status == 200) {
        final upModel = updateprofileProvider.updateProfileModel.result?[0];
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
          isEligible: upModel?.isEligible.toString(),
          isSubscription: upModel?.isSubscription.toString(),
        );

        Utils().hideProgress(context);
        Navigator.pop(context);
        if (!mounted) return;
        profileProvider.getprofile(context, Constant.userID);

        /// Build updated ChatUserModel using API response
        ChatUserModel updatedModel = ChatUserModel(
          id: upModel?.id.toString() ?? "",
          biodata: upModel?.description ?? "",
          chattingWith: "",
          createdAt: upModel?.createdAt ?? "",
          pushToken: strDeviceToken ?? "",
          email: upModel?.email ?? "",
          name: upModel?.fullName ?? "",
          photoUrl: upModel?.image ?? "",
          userid: upModel?.firebaseId ?? "",
          updatedAt: DateTime.now().toIso8601String(),
          mobileNumber:
              "${upModel?.countryCode ?? ""} ${upModel?.mobileNumber ?? ""}",
          userName: upModel?.userName ?? "",
        );

        /// Update Firebase Firestore using clean ChatUserModel
        await FirebaseFirestore.instance
            .collection(FirestoreConstants.pathUserCollection)
            .doc(upModel?.firebaseId)
            .update(updatedModel.toJson());

        printLog("Firebase user profile updated successfully.");
        /* Profile api call */
      } else {
        if (!mounted) return;
        Utils().hideProgress(context);
        Utils.displaySuccessMotionToast(
          context,
          "error",
          "${updateprofileProvider.updateProfileModel.message}",
          false,
        );
      }
    } catch (e) {
      printLog(e.toString());
      if (!mounted) return;
      Utils().hideProgress(context);
      Utils.displaySuccessMotionToast(
        context,
        "error",
        "${updateprofileProvider.updateProfileModel.message}",
        false,
      );
    }
  }
}
