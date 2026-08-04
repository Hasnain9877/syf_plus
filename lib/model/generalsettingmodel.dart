// To parse this JSON data, do
//
//     final generalsettingModel = generalsettingModelFromJson(jsonString);

import 'dart:convert';

GeneralsettingModel generalsettingModelFromJson(String str) =>
    GeneralsettingModel.fromJson(json.decode(str));

String generalsettingModelToJson(GeneralsettingModel data) =>
    json.encode(data.toJson());

class GeneralsettingModel {
  int? status;
  String? message;
  List<Result>? result;

  GeneralsettingModel({this.status, this.message, this.result});

  factory GeneralsettingModel.fromJson(Map<String, dynamic> json) =>
      GeneralsettingModel(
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
  String? key;
  String? value;
  String? createdAt;
  String? updatedAt;

  Result({this.id, this.key, this.value, this.createdAt, this.updatedAt});

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    key: json["key"],
    value: json["value"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}
