// To parse this JSON data, do
//
//     final userGiftModel = userGiftModelFromJson(jsonString);

import 'dart:convert';

UserGiftModel userGiftModelFromJson(String str) =>
    UserGiftModel.fromJson(json.decode(str));

String userGiftModelToJson(UserGiftModel data) => json.encode(data.toJson());

class UserGiftModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  UserGiftModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory UserGiftModel.fromJson(Map<String, dynamic> json) => UserGiftModel(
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
  String? name;
  String? image;
  int? price;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? transactionCount;
  int? isBuy;

  Result({
    this.id,
    this.name,
    this.image,
    this.price,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.transactionCount,
    this.isBuy,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    name: json["name"],
    image: json["image"],
    price: json["price"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    transactionCount: json["transaction_count"],
    isBuy: json["is_buy"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "image": image,
    "price": price,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "transaction_count": transactionCount,
    "is_buy": isBuy,
  };
}
