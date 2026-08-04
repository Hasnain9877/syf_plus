// To parse this JSON data, do
//
//     final coinPackageModel = coinPackageModelFromJson(jsonString);

import 'dart:convert';

CoinPackageModel coinPackageModelFromJson(String str) =>
    CoinPackageModel.fromJson(json.decode(str));

String coinPackageModelToJson(CoinPackageModel data) =>
    json.encode(data.toJson());

class CoinPackageModel {
  int? status;
  String? message;
  List<Result>? result;

  CoinPackageModel({this.status, this.message, this.result});

  factory CoinPackageModel.fromJson(Map<String, dynamic> json) =>
      CoinPackageModel(
        status: json["status"],
        message: json["message"],
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result == null
        ? []
        : List<dynamic>.from(result!.map((x) => x.toJson())),
  };
}

class Result {
  int? id;
  String? name;
  String? image;
  int? price;
  int? coin;
  String? androidProductPackage;
  String? iosProductPackage;
  String? webProductPackage;
  int? status;
  String? createdAt;
  String? updatedAt;

  Result({
    this.id,
    this.name,
    this.image,
    this.price,
    this.coin,
    this.androidProductPackage,
    this.iosProductPackage,
    this.webProductPackage,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    name: json["name"],
    image: json["image"],
    price: json["price"],
    coin: json["coin"],
    androidProductPackage: json["android_product_package"],
    iosProductPackage: json["ios_product_package"],
    webProductPackage: json["web_product_package"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "image": image,
    "price": price,
    "coin": coin,
    "android_product_package": androidProductPackage,
    "ios_product_package": iosProductPackage,
    "web_product_package": webProductPackage,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
