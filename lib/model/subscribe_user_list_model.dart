// To parse this JSON data, do
//
//     final subscribeUserListModel = subscribeUserListModelFromJson(jsonString);

import 'dart:convert';

SubscribeUserListModel subscribeUserListModelFromJson(String str) =>
    SubscribeUserListModel.fromJson(json.decode(str));

String subscribeUserListModelToJson(SubscribeUserListModel data) =>
    json.encode(data.toJson());

class SubscribeUserListModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  SubscribeUserListModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory SubscribeUserListModel.fromJson(Map<String, dynamic> json) =>
      SubscribeUserListModel(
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
  int? userId;
  int? subUserId;
  int? price;
  int? commission;
  int? subUserEarning;
  String? transactionId;
  String? expiryDate;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? userName;
  String? fullName;
  String? userImage;

  Result({
    this.id,
    this.userId,
    this.subUserId,
    this.price,
    this.commission,
    this.subUserEarning,
    this.transactionId,
    this.expiryDate,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userName,
    this.fullName,
    this.userImage,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    userId: json["user_id"],
    subUserId: json["sub_user_id"],
    price: json["price"],
    commission: json["commission"],
    subUserEarning: json["sub_user_earning"],
    transactionId: json["transaction_id"],
    expiryDate: json["expiry_date"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    userName: json["user_name"],
    fullName: json["full_name"],
    userImage: json["user_image"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "sub_user_id": subUserId,
    "price": price,
    "commission": commission,
    "sub_user_earning": subUserEarning,
    "transaction_id": transactionId,
    "expiry_date": expiryDate,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "user_name": userName,
    "full_name": fullName,
    "user_image": userImage,
  };
}
