// To parse this JSON data, do
//
//     final userListModel = userListModelFromJson(jsonString);

import 'dart:convert';

UserListModel userListModelFromJson(String str) =>
    UserListModel.fromJson(json.decode(str));

String userListModelToJson(UserListModel data) => json.encode(data.toJson());

class UserListModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  UserListModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory UserListModel.fromJson(Map<String, dynamic> json) => UserListModel(
    status: json["status"],
    message: json["message"],
    result: json["result"] == null
        ? []
        : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
    totalRows: json["total_rows"],
    totalPage: json["total_page"],
    currentPage: json["current_page"],
    morePage: json["more_page"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result == null
        ? []
        : List<dynamic>.from(result!.map((x) => x.toJson())),
    "total_rows": totalRows,
    "total_page": totalPage,
    "current_page": currentPage,
    "more_page": morePage,
  };
}

class Result {
  int? id;
  String? firebaseId;
  int? role;
  dynamic isVerified;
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
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isBuy;
  int? isFollow;
  int? following;
  int? followers;
  int? friendsCount;
  String? friendsImage;
  int? otherFollowers;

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
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isBuy,
    this.isFollow,
    this.following,
    this.followers,
    this.friendsCount,
    this.friendsImage,
    this.otherFollowers,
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
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isBuy: json["is_buy"],
    isFollow: json["is_follow"],
    following: json["following"],
    followers: json["followers"],
    friendsCount: json["friends_count"],
    friendsImage: json["friends_image"],
    otherFollowers: json["other_followers"],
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
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_buy": isBuy,
    "is_follow": isFollow,
    "following": following,
    "followers": followers,
    "friends_count": friendsCount,
    "friends_image": friendsImage,
    "other_followers": otherFollowers,
  };
}
