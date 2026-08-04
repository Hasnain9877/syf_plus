// To parse this JSON data, do
//
//     final userBlockModel = userBlockModelFromJson(jsonString);

import 'dart:convert';

UserBlockModel userBlockModelFromJson(String str) =>
    UserBlockModel.fromJson(json.decode(str));

String userBlockModelToJson(UserBlockModel data) => json.encode(data.toJson());

class UserBlockModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  UserBlockModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory UserBlockModel.fromJson(Map<String, dynamic> json) => UserBlockModel(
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
  int? status;
  String? createdAt;
  String? updatedAt;

  Result({
    this.id,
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
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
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
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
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
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
