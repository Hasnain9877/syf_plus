// To parse this JSON data, do
//
//     final hasTagModel = hasTagModelFromJson(jsonString);

import 'dart:convert';

HasTagModel hasTagModelFromJson(String str) =>
    HasTagModel.fromJson(json.decode(str));

String hasTagModelToJson(HasTagModel data) => json.encode(data.toJson());

class HasTagModel {
  int? status;
  String? message;
  List<Result>? result;

  HasTagModel({this.status, this.message, this.result});

  factory HasTagModel.fromJson(Map<String, dynamic> json) => HasTagModel(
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
  int? totalUsed;
  int? status;
  String? createdAt;
  String? updatedAt;

  Result({
    this.id,
    this.name,
    this.totalUsed,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    name: json["name"],
    totalUsed: json["total_used"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "total_used": totalUsed,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
