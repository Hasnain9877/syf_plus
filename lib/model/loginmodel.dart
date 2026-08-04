// To parse this JSON data, do
//
//     final loginModel = loginModelFromJson(jsonString);

import 'dart:convert';

LoginModel loginModelFromJson(String str) =>
    LoginModel.fromJson(json.decode(str));

String loginModelToJson(LoginModel data) => json.encode(data.toJson());

class LoginModel {
  int? status;
  String? message;
  List<Result>? result;
  String? code;
  String? registeredEmail;

  LoginModel({this.status, this.message, this.result, this.code, this.registeredEmail});

  factory LoginModel.fromJson(Map<String, dynamic> json) => LoginModel(
    status: json["status"],
    message: json["message"],
    code: json["code"],
    registeredEmail: json["registered_email"],
    result: json["result"] == null
        ? []
        : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "code": code,
    "registered_email": registeredEmail,
    "result": result == null
        ? []
        : List<dynamic>.from(result!.map((x) => x.toJson())),
  };
}

class Result {
  int? id;
  String? firebaseId;
  int? role;
  int? isVerified;
  String? userName;
  String? fullName;
  String? email;
  String? countryCode;
  String? mobileNumber;
  String? countryName;
  String? description;
  int? type;
  String? image;
  int? deviceType;
  String? deviceToken;
  int? walletBalance;
  int? walletEarning;
  int? isPrivate;
  int? isEligible;
  int? isSubscription;
  int? subPrice;
  String? subDescription;
  int? isGrowNotified;
  int? isDropNotified;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isBuy;
  int? followers;
  String? packageName;
  dynamic packagePrice;
  String? packageImage;

  Result({
    this.id,
    this.firebaseId,
    this.role,
    this.isVerified,
    this.userName,
    this.fullName,
    this.email,
    this.countryCode,
    this.mobileNumber,
    this.countryName,
    this.description,
    this.type,
    this.image,
    this.deviceType,
    this.deviceToken,
    this.walletBalance,
    this.walletEarning,
    this.isPrivate,
    this.isEligible,
    this.isSubscription,
    this.subPrice,
    this.subDescription,
    this.isGrowNotified,
    this.isDropNotified,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isBuy,
    this.followers,
    this.packageName,
    this.packagePrice,
    this.packageImage,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    firebaseId: json["firebase_id"],
    role: json["role"],
    isVerified: json["is_verified"],
    userName: json["user_name"],
    fullName: json["full_name"],
    email: json["email"],
    countryCode: json["country_code"],
    mobileNumber: json["mobile_number"],
    countryName: json["country_name"],
    description: json["description"],
    type: json["type"],
    image: json["image"],
    deviceType: json["device_type"],
    deviceToken: json["device_token"],
    walletBalance: json["wallet_balance"],
    walletEarning: json["wallet_earning"],
    isPrivate: json["is_private"],
    isEligible: json["is_eligible"],
    isSubscription: json["is_subscription"],
    subPrice: json["sub_price"],
    subDescription: json["sub_description"],
    isGrowNotified: json["is_grow_notified"],
    isDropNotified: json["is_drop_notified"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isBuy: json["is_buy"],
    followers: json["followers"],
    packageName: json["package_name"],
    packagePrice: json["package_price"],
    packageImage: json["package_image"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "firebase_id": firebaseId,
    "role": role,
    "is_verified": isVerified,
    "user_name": userName,
    "full_name": fullName,
    "email": email,
    "country_code": countryCode,
    "mobile_number": mobileNumber,
    "country_name": countryName,
    "description": description,
    "type": type,
    "image": image,
    "device_type": deviceType,
    "device_token": deviceToken,
    "wallet_balance": walletBalance,
    "wallet_earning": walletEarning,
    "is_private": isPrivate,
    "is_eligible": isEligible,
    "is_subscription": isSubscription,
    "sub_price": subPrice,
    "sub_description": subDescription,
    "is_grow_notified": isGrowNotified,
    "is_drop_notified": isDropNotified,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_buy": isBuy,
    "followers": followers,
    "package_name": packageName,
    "package_price": packagePrice,
    "package_image": packageImage,
  };
}
